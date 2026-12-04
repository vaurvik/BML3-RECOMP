#include "stick_map.hpp"
#include <cstdint>
#include <cstdio>
#include <cstdlib>

int main(int argc, char **argv) {
    if (argc != 5) return 2;
    const int in_x = std::atoi(argv[1]), in_y = std::atoi(argv[2]);
    const int expected_x = std::atoi(argv[3]), expected_y = std::atoi(argv[4]);
    std::uint8_t x = 0, y = 0;
    stick_map::to_bytes(in_x, in_y, x, y);
    if (x != expected_x || y != expected_y) {
        std::fprintf(stderr, "got %u,%u, expected %d,%d\n", x, y, expected_x, expected_y);
        return 1;
    }
    return 0;
}
