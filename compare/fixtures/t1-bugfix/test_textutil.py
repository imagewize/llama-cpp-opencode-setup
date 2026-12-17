import unittest
from textutil import truncate, slugify, parse_duration


class T(unittest.TestCase):
    def test_truncate_short(self):
        self.assertEqual(truncate("hello", 10), "hello")

    def test_truncate_exact(self):
        self.assertEqual(truncate("hello", 5), "hello")

    def test_truncate_long(self):
        self.assertEqual(truncate("hello world", 6), "hello\u2026")

    def test_slugify_basic(self):
        self.assertEqual(slugify("Hello, World!"), "hello-world")

    def test_slugify_edges(self):
        self.assertEqual(slugify("  --Already Slugged--  "), "already-slugged")

    def test_duration_hm(self):
        self.assertEqual(parse_duration("1h30m"), 5400)

    def test_duration_s(self):
        self.assertEqual(parse_duration("45s"), 45)

    def test_duration_all(self):
        self.assertEqual(parse_duration("1h2m3s"), 3723)


if __name__ == "__main__":
    unittest.main()
