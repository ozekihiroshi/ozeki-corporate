"""Check the archive itself, including files added under distribution directories."""
import sys
from pathlib import Path
from zipfile import ZipFile
import json
import re

def check(ok, message):
    if not ok:
        raise SystemExit(message)

path = Path(sys.argv[1])
with ZipFile(path) as archive:
    names = archive.namelist()
    check(len(names) == len(set(names)), "Duplicate archive entry")
    for name in names:
        check(name.startswith("ozeki-corporate/") and ".." not in Path(name).parts,
              f"Unexpected path {name}")
        if name.endswith(".json"):
            json.loads(archive.read(name))
    def read(name):
        return archive.read("ozeki-corporate/" + name).decode("utf-8")
    css, doc = read("style.css"), read("readme.txt")
    for field in ("Requires at least", "Tested up to", "Requires PHP", "Version"):
        pattern = "^" + field + r": (.+)$"
        values = re.findall(pattern, css, re.M)
        check(len(values) == 1 and values == re.findall(pattern, doc, re.M),
              f"Inconsistent or missing {field}")
    version = values[0]
    check(path.name == f"ozeki-corporate-{version}.zip", "Wrong archive version")
    check(re.findall(r"^= ([0-9.]+) =$", doc, re.M)[:1] == [version], "Missing release notes")
    check(f'Project-Id-Version: Ozeki Corporate {version}\\n"' in read("languages/ozeki-corporate.pot"),
          "Outdated translation template")
    for required in ("theme.json", "templates/index.html", "functions.php"):
        check(read(required).strip(), f"Empty {required}")
print("Verified", path.name)
