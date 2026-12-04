import unittest

from inspect_message_table import inspect


class MessageTableTest(unittest.TestCase):
    def test_duplicate_identifiers_are_not_discarded(self):
        result = inspect('same\t\u65e5\u672c\r\nsame\t\u6587\u5b57\\nA\r\n--- End ---\r\n'.encode('shift_jis'))
        self.assertEqual(result['entry_count'], 2)
        self.assertEqual(result['duplicate_keys'], {'same': 2})
        self.assertEqual(result['duplicate_keys_with_distinct_values'], ['same'])
        self.assertEqual(result['entries_with_literal_backslash_n'], 1)

    def test_invalid_encoding_is_rejected(self):
        with self.assertRaises(UnicodeDecodeError):
            inspect(b'key\t\xff')


if __name__ == '__main__':
    unittest.main()
