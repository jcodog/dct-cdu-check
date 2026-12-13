import unittest

from release import MOD, version_for_push


class ReleaseVersion(unittest.TestCase):
    def test_initial(self):
        self.assertEqual(version_for_push("0.4.0", [], []), "0.4.0")

    def test_patch_and_explicit_bump(self):
        tags = [f"{MOD}-v0.1.9", f"{MOD}-v0.1.10", "other-v8.0.0", f"{MOD}-v2.0.0-beta"]
        self.assertEqual(version_for_push("0.1.9", tags, []), "0.1.11")
        self.assertEqual(version_for_push("0.2.0", tags, []), "0.2.0")

    def test_retry_preserves_version(self):
        tags = [f"{MOD}-v1.2.3"]
        self.assertEqual(version_for_push("1.2.3", tags, tags), "1.2.3")

    def test_reject_invalid(self):
        with self.assertRaises(ValueError):
            version_for_push("01.2.3", [], [])


if __name__ == "__main__":
    unittest.main()
