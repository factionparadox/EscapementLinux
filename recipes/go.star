# The Go toolchain, used to build Escapement's own programs.
#
# This is the official binary release from go.dev, unpacked as it is:
# building Go from source needs an earlier Go to build it with, so starting
# from the release is the standard way in.
package(
    name = "go",
    version = "1.25.5",
    binary = "https://go.dev/dl/go1.25.5.linux-amd64.tar.gz",
    sha256 = "9e9b755d63b36acf30c12a9a3fc379243714c1c6d3dd72861da637f336ebb35b",
    build = unpack(
        to = "lib/go",
        link = {
            "bin/go": "lib/go/bin/go",
            "bin/gofmt": "lib/go/bin/gofmt",
        },
    ),
)
