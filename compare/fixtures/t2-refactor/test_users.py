import pathlib
import unittest
from users import fetch_user
import api, report


class T(unittest.TestCase):
    def test_fetch(self):
        self.assertEqual(fetch_user(1)["name"], "Ada")

    def test_deleted_hidden_by_default(self):
        self.assertIsNone(fetch_user(2))

    def test_deleted_included(self):
        self.assertEqual(fetch_user(2, include_deleted=True)["name"], "Bob")

    def test_keyword_only(self):
        with self.assertRaises(TypeError):
            fetch_user(2, True)

    def test_param_named_user_id(self):
        self.assertEqual(fetch_user(user_id=1)["name"], "Ada")

    def test_api(self):
        self.assertEqual(api.user_name(1), "Ada")
        self.assertEqual(api.user_name(2), "unknown")

    def test_report(self):
        self.assertEqual(report.report([1, 2]), ["1: Ada"])

    def test_old_name_gone(self):
        for f in pathlib.Path(".").glob("*.py"):
            if f.name != "test_users.py":
                self.assertNotIn("get_user", f.read_text(), f.name)


if __name__ == "__main__":
    unittest.main()
