import unittest
from lru import LRUCache


class T(unittest.TestCase):
    def test_basic(self):
        c = LRUCache(2)
        c.put("a", 1)
        c.put("b", 2)
        self.assertEqual(c.get("a"), 1)
        self.assertEqual(len(c), 2)

    def test_evicts_lru(self):
        c = LRUCache(2)
        c.put("a", 1)
        c.put("b", 2)
        c.get("a")
        c.put("c", 3)
        self.assertNotIn("b", c)
        self.assertIn("a", c)
        self.assertIn("c", c)

    def test_update_refreshes(self):
        c = LRUCache(2)
        c.put("a", 1)
        c.put("b", 2)
        c.put("a", 10)
        c.put("c", 3)
        self.assertEqual(c.get("a"), 10)
        self.assertIsNone(c.get("b"))

    def test_peek_no_recency_no_stats(self):
        c = LRUCache(2)
        c.put("a", 1)
        c.put("b", 2)
        self.assertEqual(c.peek("a"), 1)
        c.put("c", 3)
        self.assertNotIn("a", c)
        self.assertEqual(c.stats(), {"hits": 0, "misses": 0})

    def test_stats(self):
        c = LRUCache(1)
        c.put("a", 1)
        c.get("a")
        c.get("zzz")
        c.get("zzz", 5)
        self.assertEqual(c.stats(), {"hits": 1, "misses": 2})

    def test_default(self):
        self.assertEqual(LRUCache(1).get("x", 7), 7)

    def test_keys_order(self):
        c = LRUCache(3)
        for k in "abc":
            c.put(k, 0)
        c.get("a")
        self.assertEqual(c.keys(), ["b", "c", "a"])

    def test_contains_no_recency(self):
        c = LRUCache(2)
        c.put("a", 1)
        c.put("b", 2)
        self.assertIn("a", c)
        c.put("c", 3)
        self.assertNotIn("a", c)

    def test_bad_capacity(self):
        for bad in (0, -1, 1.5, "2"):
            with self.assertRaises(ValueError):
                LRUCache(bad)


if __name__ == "__main__":
    unittest.main()
