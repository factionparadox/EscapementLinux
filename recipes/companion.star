# The companion's voice: a language model running on this machine, so what
# it hears never leaves it.
#
# llama-server is llama.cpp's server, built from its release tag and
# pinned by commit (git(...) refuses anything else). It's built with
# Vulkan, so the model runs on the GPU (an Intel or AMD laptop's included,
# through mesa's drivers, which the installer adds for the hardware it
# finds) and falls back to the CPU without one. Titanium starts it when the
# companion is talked to and stops it after companion(unload_after = …)
# without a word, unless companion(loading = "always").
#
# The models are one file each (GGUF, 4-bit), from Hugging Face, checked
# against the SHA-256 Hugging Face publishes for the file. companion(model
# = "companion-8b") in config.star is all it takes: wind adds the model and
# the server.
#
#     companion-3b   Llama 3.2 3B Instruct     2.0 GB   quick and light
#     companion-8b   Llama 3.1 8B Instruct     4.9 GB   warm and coherent
#     companion-14b  Qwen 2.5 14B Instruct     9.0 GB   most natural, slower

LLAMA_TAG = "b13442"
LLAMA_COMMIT = "e1c548b6be9366e4186d13419877fcdf4cf3e9aa"

package(
    name = "llama-server",
    version = LLAMA_TAG,
    description = "llama.cpp's server, for the companion's voice",
    sources = [git("https://github.com/ggml-org/llama.cpp", ref = LLAMA_TAG, commit = LLAMA_COMMIT)] + [
        # Its Vulkan backend builds its own Shaderc (the shader compiler)
        # from these, at the revisions its ggml/src/ggml-vulkan/cmake/
        # shaderc/sources.json pins. llama.cpp would download them while
        # building; here they're fetched first, by commit, so the build
        # itself needs no network.
        git("https://github.com/" + repo, commit = commit, name = name)
        for name, repo, commit in [
            ("shaderc", "google/shaderc", "b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc"),
            ("glslang", "KhronosGroup/glslang", "e1b562a8bed273a02f30b59b66a5d499793cede5"),
            ("spirv-tools", "KhronosGroup/SPIRV-Tools", "ef96ed763b43b59b33b31b362f09a02b729fa1c9"),
            ("spirv-headers", "KhronosGroup/SPIRV-Headers", "04fd3caa1e8267e4d95c806cad901181728e1006"),
        ]
    ],
    # glslc (shaderc) compiles the Vulkan shaders while building
    deps = ["cmake", "ninja", "gcc", "bash", "coreutils", "sed", "grep", "findutils",
            "vulkan-headers", "vulkan-icd-loader", "shaderc", "glslang", "spirv-headers",
            "python"],  # SPIRV-Tools generates code with Python while building
    needs = ["glibc", "gcc-libs", "vulkan-icd-loader"],
    # One program, nothing else: the server only (no tests, no examples,
    # no web page, no HTTPS: it only listens on this machine), built for
    # any x86-64 rather than this CPU, with no downloading of models by
    # itself (wind does that, pinned). It builds in a build root, since it
    # runs the store's own cmake and gcc. Titanium starts it with a new
    # API key each time, so only Titanium can talk to it.
    build = script(build_root = True, body = """
# The sources sit side by side in $SRC: llama.cpp, and Shaderc and the
# three it needs, which go where a Shaderc checkout keeps them.
cd "$SRC"
mkdir -p shaderc/third_party
mv glslang spirv-tools spirv-headers shaderc/third_party/
cd llama.cpp
cmake -S . -B _build -G Ninja -DCMAKE_BUILD_TYPE=Release \
    -DGGML_VULKAN_SHADERC_SOURCE_DIR="$SRC/shaderc" \
    -DBUILD_SHARED_LIBS=OFF -DGGML_NATIVE=OFF -DGGML_VULKAN=ON -DGGML_BACKEND_DL=OFF \
    -DLLAMA_CURL=OFF -DLLAMA_OPENSSL=OFF -DLLAMA_USE_PREBUILT_UI=OFF \
    -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF \
    -DLLAMA_BUILD_SERVER=ON -DLLAMA_BUILD_TOOLS=ON
cmake --build _build -j "$JOBS" --target llama-server
install -Dm755 _build/bin/llama-server "$OUT/usr/bin/llama-server"
install -Dm644 LICENSE "$OUT/usr/share/licenses/llama-server/LICENSE"
"""),
)

def model(name, repo, file, size, sha256, about):
    """A voice model: one GGUF file, installed where Titanium looks for
    the companion's model (/usr/share/escapement/companion/NAME.gguf)."""
    package(
        name = name,
        version = "1",
        description = "The companion's voice: " + about,
        sources = [fetch(
            "https://huggingface.co/%s/resolve/main/%s" % (repo, file),
            sha256 = sha256,
            extract = False,
        )],
        needs = ["llama-server"],
        build = script("""
install -Dm644 "$SRC/%s" "$OUT/usr/share/escapement/companion/%s.gguf"
""" % (file, name)),
    )

model("companion-3b", "bartowski/Llama-3.2-3B-Instruct-GGUF", "Llama-3.2-3B-Instruct-Q4_K_M.gguf",
      2019377696, "6c1a2b41161032677be168d354123594c0e6e67d2b9227c84f296ad037c728ff",
      "Llama 3.2 3B Instruct, 4-bit")
model("companion-8b", "bartowski/Meta-Llama-3.1-8B-Instruct-GGUF", "Meta-Llama-3.1-8B-Instruct-Q4_K_M.gguf",
      4920739232, "7b064f5842bf9532c91456deda288a1b672397a54fa729aa665952863033557c",
      "Llama 3.1 8B Instruct, 4-bit")
model("companion-14b", "bartowski/Qwen2.5-14B-Instruct-GGUF", "Qwen2.5-14B-Instruct-Q4_K_M.gguf",
      8988110976, "e47ad95dad6ff848b431053b375adb5d39321290ea2c638682577dafca87c008",
      "Qwen 2.5 14B Instruct, 4-bit")
