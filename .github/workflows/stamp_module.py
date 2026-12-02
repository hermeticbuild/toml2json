"""Write the release MODULE.bazel with the checksums of the uploaded binaries."""

import re
import sys
from pathlib import Path

tag = sys.argv[1]
if not re.fullmatch(r"v[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?", tag):
    sys.exit(f"Invalid release tag: {tag}")

module = Path("MODULE.bazel").read_text()
checksums = {}
for line in Path("dist/SHA256.txt").read_text().splitlines():
    digest, filename = line.split()
    checksums[filename] = digest


def stamp_binary(match):
    platform, suffix = match.groups()
    filename = f"toml2json_{platform}{suffix}"
    if filename not in checksums:
        sys.exit(f"Missing checksum for {filename}")
    return f'("{platform}", "{checksums.pop(filename)}", "{suffix}")'


module, versions = re.subn(
    r'(^module\([^)]*\bversion = )"[^"]+"', rf'\1"{tag[1:]}"', module, flags=re.M
)
module, urls = re.subn(
    r"/releases/download/[^/]+/toml2json_", f"/releases/download/{tag}/toml2json_", module
)
if versions != 1 or urls != 1:
    sys.exit("Expected one module version and one binary URL in MODULE.bazel")

module = re.sub(r'\("(\w+)", "[0-9a-f]{64}", "([^"]*)"\)', stamp_binary, module)
if checksums:
    sys.exit(f"Binaries missing from MODULE.bazel: {', '.join(checksums)}")

sys.stdout.write(module)
