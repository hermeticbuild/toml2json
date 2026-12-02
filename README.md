# toml2json

`toml2json` reads a TOML file and writes JSON to stdout.

```sh
toml2json input.toml > output.json
```

## Bazel

Use `toml.decode_file(ctx, path)` to parse TOML files in repository rules and
module extensions. It returns the document as a Starlark dictionary.

This example converts your project's `Cargo.toml` to `@manifest//:manifest.json`.
It assumes a checkout of `toml2json` at `../toml2json`.

Create `manifest_repo.bzl` in your project.

```starlark
load("@toml2json//toml:defs.bzl", "toml")

def _manifest_repo_impl(ctx):
    manifest = toml.decode_file(ctx, ctx.attr.manifest)
    ctx.file("manifest.json", json.encode(manifest))
    ctx.file("BUILD.bazel", 'exports_files(["manifest.json"])')

manifest_repo = repository_rule(
    implementation = _manifest_repo_impl,
    attrs = {
        "manifest": attr.label(mandatory = True),
    },
)
```

Export `Cargo.toml` in your project's `BUILD.bazel`.

```starlark
exports_files(["Cargo.toml"])
```

Add the dependency and repository rule to `MODULE.bazel`.

```starlark
bazel_dep(name = "toml2json", version = "0.0.28")

local_path_override(
    module_name = "toml2json",
    path = "../toml2json",
)

manifest_repo = use_repo_rule("//:manifest_repo.bzl", "manifest_repo")

manifest_repo(
    name = "manifest",
    manifest = "//:Cargo.toml",
)
```
