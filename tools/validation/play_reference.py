#!/usr/bin/env python3
"""Capture a bounded Play! reference session inside an existing X display."""
import argparse
import hashlib
import os
from pathlib import Path
import subprocess
import time


def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b''):
            h.update(chunk)
    return h.hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('app', type=Path, help='extracted AppImage AppRun')
    parser.add_argument('disc', type=Path)
    parser.add_argument('output', type=Path, help='new private output directory')
    parser.add_argument('--seconds', type=int, nargs='+', default=[10, 25, 40])
    args = parser.parse_args()
    if any(s <= 0 for s in args.seconds) or args.seconds != sorted(set(args.seconds)):
        parser.error('capture times must be positive and strictly increasing')
    args.output.mkdir(parents=True, exist_ok=False)
    env = os.environ.copy()
    env.update(QT_QPA_PLATFORM='xcb', ALSOFT_DRIVERS='null', SDL_AUDIODRIVER='dummy',
               XDG_CONFIG_HOME=str(args.output / 'config'), XDG_DATA_HOME=str(args.output / 'data'))
    command = [str(args.app), '--disc', str(args.disc)]
    (args.output / 'config.txt').write_text(
        f'disc_sha256={digest(args.disc)}\ncommand={command!r}\n'
        f'DISPLAY={env.get("DISPLAY", "")} QT_QPA_PLATFORM=xcb ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy\n'
        f'screenshots_seconds={args.seconds!r}\n')
    with (args.output / 'run.log').open('wb') as log:
        proc = subprocess.Popen(command, env=env, stdout=log, stderr=subprocess.STDOUT)
        started = time.monotonic()
        try:
            for seconds in args.seconds:
                time.sleep(max(0, started + seconds - time.monotonic()))
                if proc.poll() is not None:
                    break
                subprocess.run(['import', '-window', 'root', str(args.output / f'screen-{seconds}.png')],
                               env=env, stdout=log, stderr=subprocess.STDOUT, timeout=10, check=False)
        finally:
            if proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
            (args.output / 'exit-code.txt').write_text(f'{proc.returncode}\n')


if __name__ == '__main__':
    main()
