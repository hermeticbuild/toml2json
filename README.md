# toml2json

Run `toml2json input.toml` to write the converted JSON to stdout.
Builds with TOML's fast_hash feature emit object keys in source order.

## Bazel

Declare `bazel_dep(name = "toml2json", version = "0.0.27")` for a registry
that includes this module. To test a checkout, add a `local_path_override`
for `toml2json` in the root module.

Use the same TOML decoder from repository rules and module extensions.

```starlark
load("@toml2json//toml:defs.bzl", "toml")

def _repo_impl(ctx):
    data = toml.decode_file(ctx, ctx.attr.manifest)
    ctx.file("manifest.json", json.encode(data))
```

The helper uses checksum-pinned v0.0.26 release binaries for Linux, macOS,
and Windows on x86-64 and ARM64. Repository evaluation runs before Bazel
can build a Rust target, so the prebuilt dependencies are independent of
the source build.

The release workflow also builds and smoke-tests x86-64 binaries natively
on FreeBSD, NetBSD, and OpenBSD.
