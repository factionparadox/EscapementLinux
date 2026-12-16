# GNU Hello: prints a greeting. It does nothing useful, which is the point:
# it is the smallest real autotools package, so it is how a new build
# machine is checked before anything that matters is built on it.
#
#     sys packages        # with "hello" in config.star's packages()
#     hello               # once switched: "Hello, world!"
package(
    name = "hello",
    version = "2.12.1",
    source = "https://ftp.gnu.org/gnu/hello/hello-2.12.1.tar.gz",
    sha256 = "8d99142afd92576f30b0cd7cb42a8dc6809998bc5d607d88761f512e26c7db20",
    build = configure(args = ["--disable-nls"]),
)
