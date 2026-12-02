#!/usr/bin/env bash
set -euo pipefail

tag=$1

# release_ruleset downloads each build artifact into its own directory.
mkdir dist
cp bazel-binaries/toml2json_* freebsd-binary/toml2json_* openbsd-binary/toml2json_* dist/
(cd dist && shasum -a 256 toml2json_* > SHA256.txt)

python3 .github/workflows/stamp_module.py "$tag" > dist/MODULE.bazel
git archive --prefix="toml2json-${tag#v}/" \
    --add-file=dist/MODULE.bazel --output="dist/toml2json-$tag.tar.gz" \
    HEAD . ':!MODULE.bazel'

cat <<EOF
\`\`\`starlark
bazel_dep(name = "toml2json", version = "${tag#v}")
\`\`\`
EOF
