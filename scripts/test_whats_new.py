#!/usr/bin/env python3
"""What's New per language: a version section's "(tr)" blocks reach only that
language, and the main block stays the fallback. No network, no keys:

    python3 scripts/test_whats_new.py
"""
import os
import sys
import tempfile
import unittest
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import release  # noqa: E402

NOTES = """# Notes

## 9.9.9 (build 1)

**What's New in This Version:**

```
English line
```

**What's New in This Version (tr):**

```
Türkçe satır
```

**What's New in This Version (pt-BR):**

```
Linha em português
```

**Notes for the reviewer:**

```
Notes
```

## 9.9.8 (build 0)

**What's New in This Version (de-DE):**

```
Nicht diese Version
```
"""


class WhatsNewTests(unittest.TestCase):
    def setUp(self):
        handle, self.path = tempfile.mkstemp(suffix=".md")
        with os.fdopen(handle, "w", encoding="utf-8") as f:
            f.write(NOTES)
        self.patch = mock.patch.object(release, "NOTES", self.path)
        self.patch.start()

    def tearDown(self):
        self.patch.stop()
        os.remove(self.path)

    def test_main_block_is_unchanged(self):
        whats_new, notes, _ = release.section("9.9.9")
        self.assertEqual(whats_new, "English line")
        self.assertEqual(notes, "Notes")

    def test_languages_come_from_their_own_version_only(self):
        self.assertEqual(release.localized_whats_new("9.9.9"),
                         {"tr": "Türkçe satır", "pt-BR": "Linha em português"})

    def test_a_version_without_translations_has_none(self):
        self.assertEqual(release.localized_whats_new("1.2.3"), {})


if __name__ == "__main__":
    unittest.main()
