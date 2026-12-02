"""TOML decoding for Bazel repository rules and module extensions."""

load("@platforms//host:constraints.bzl", "HOST_CONSTRAINTS")

def _host_binary():
    for os, asset_os in [("osx", "darwin"), ("linux", "linux"), ("windows", "windows")]:
        if "@platforms//os:" + os not in HOST_CONSTRAINTS:
            continue
        for cpu, arch in [("x86_64", "amd64"), ("aarch64", "arm64")]:
            if "@platforms//cpu:" + cpu in HOST_CONSTRAINTS:
                return Label("@toml2json_%s_%s//file:downloaded" % (asset_os, arch))
    return None

_HOST_BINARY = _host_binary()

def _decode_file(ctx, path):
    """Returns the parsed TOML document from a path or label."""
    if _HOST_BINARY == None:
        fail("No toml2json binary for host constraints %s" % HOST_CONSTRAINTS)
    result = ctx.execute([_HOST_BINARY, path])
    if result.return_code != 0:
        fail("toml2json failed for %s: %s%s" % (path, result.stdout, result.stderr))
    return json.decode(result.stdout)

toml = struct(decode_file = _decode_file)
