"""TOML decoding for Bazel repository rules and module extensions."""

load("@platforms//host:constraints.bzl", "HOST_CONSTRAINTS")

def _host_binary():
    for os, cpu, platform in [
        ("osx", "x86_64", "darwin_amd64"),
        ("osx", "aarch64", "darwin_arm64"),
        ("linux", "x86_64", "linux_amd64"),
        ("linux", "aarch64", "linux_arm64"),
        ("windows", "x86_64", "windows_amd64"),
        ("windows", "aarch64", "windows_arm64"),
        ("freebsd", "x86_64", "freebsd_amd64"),
        ("freebsd", "aarch64", "freebsd_arm64"),
        ("netbsd", "x86_64", "netbsd_amd64"),
        ("openbsd", "x86_64", "openbsd_amd64"),
        ("openbsd", "aarch64", "openbsd_arm64"),
    ]:
        if "@platforms//os:" + os in HOST_CONSTRAINTS and "@platforms//cpu:" + cpu in HOST_CONSTRAINTS:
            return Label("@toml2json_%s//file:downloaded" % platform)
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
