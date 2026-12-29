"""Verify the offline corpus and the zero-based reading index."""
import hashlib
import json
from pathlib import Path

resources = Path(__file__).resolve().parents[1] / "Resources"
text = (resources / "quran.txt").read_bytes()
assert hashlib.sha256(text).hexdigest() == "4b91f9e6e8ac645d039e4ed85b3be492e795232a31cd22d668ac58238722e26f"
index = json.loads((resources / "index.json").read_text(encoding="utf8"))
rows = [line.split("|") for line in text.decode().splitlines() if line[:1].isdigit()]
assert len(rows) == 6236 and len(index["chapters"]) == 114
offset = 0
for n, chapter in enumerate(index["chapters"], 1):
    assert chapter["start"] == offset
    for verse in range(1, chapter["count"] + 1):
        s, v, content = rows[offset]
        assert (int(s), int(v)) == (n, verse) and content.strip()
        if verse == 1 and n not in (1, 9):
            # The reader centers the first four words on a separate line.
            parts = content.split(" ", 4)
            assert len(parts) == 5 and parts[1:4] == rows[0][2].split()[1:]
            assert parts[0] in ("بِسْمِ", "بِّسْمِ")
        offset += 1
assert offset == len(rows)
pages = index["pages"]
assert len(pages) == 604 and pages == sorted(set(pages))
assert pages[0] == 0 and pages[-1] < offset
assert rows[pages[149]][:2] == ["6", "158"]
print("Verified 114 surahs, 6,236 verses and 604 page starts.")

for name, checksum in [
    ("Hamidullah", "9834cfcd14b506a6c0223d86ac259e896f2bfb44c0823d83d827c27ffea57f03"),
    ("Saheeh", "a1778a1a56695d9b59ae910809ec46d9f4a55f05961de51cd56e6ebcf9040883"),
]:
    data = (resources / f"{name}.txt").read_bytes()
    assert hashlib.sha256(data).hexdigest() == checksum
    entries = [line.split("|", 2) for line in data.decode().splitlines() if line[:1].isdigit()]
    assert len(entries) == len(rows)
    for original, translation in zip(rows, entries):
        assert original[:2] == translation[:2] and translation[2].strip()
    print(f"Verified {len(entries)} verse references for {name}.")
