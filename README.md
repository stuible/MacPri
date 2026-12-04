# MacPri 🍎📦

**Build Windows resource indexes on your Mac. No Windows machine required.**

Every MSIX and Microsoft Store package carries a `resources.pri`, a little index
that tells Windows which icon, string or asset to use for each language, scale and theme.
Normally the only way to make one is `MakePri.exe` from the Windows SDK, so Mac developers end up
booting a VM just for that one step. 😩

MacPri is `makepri`, running natively on Apple Silicon. Point it at your package layout, and out
comes a `resources.pri` ready to pack. ✨

MacPri is a macOS-only fork of **[MakePri](https://github.com/trungnt2910/MakePri)** by Trung
Nguyen, who did the hard work of reimplementing `MakePri.exe`. Go give it a ⭐!

> MacPri runs on macOS (Apple Silicon) and nothing else. That's on purpose: dropping
> every other platform keeps it small and simple.

## Quick start 🚀

```sh
brew install cmake ninja llvm
cmake -S . -B build -G Ninja
cmake --build build
```

Your shiny new tool lives at `build/src/mrt/tools/makepri/src/makepri`. It only needs
libraries that already ship with macOS, so you can copy it wherever you like.

Want it on your `PATH`? 📍

```sh
cmake --install build --prefix ~/.local   # puts makepri in ~/.local/bin
```

By default it runs on the macOS version you built it on, or newer. To support older Macs, pass
`-DCMAKE_OSX_DEPLOYMENT_TARGET=<version>` when you configure (untested so far 🤞).

### What you need

- Xcode or the Command Line Tools (tested with Apple clang 21)
- `cmake`, `ninja` and `llvm` from Homebrew. `llvm` supplies `llvm-rc`, and it doesn't need to be on
  your `PATH`.
- A case-insensitive file system. That's the macOS default, so you're almost certainly fine. 👍
- Network access the first time you configure, to download the dependencies

## Using it 🛠️

MacPri speaks the same language as `MakePri.exe`: `createconfig`, `new`, `versioned`,
`resourcepack`, `dump` and `help`.

```sh
# 1. Make a config
makepri createconfig -cf priconfig.xml -dq en-US -pv 10.0.0 -o

# 2. Index your package layout
makepri new -pr layout -cf priconfig.xml -mn layout/AppxManifest.xml -of resources.pri -o

# 3. Peek inside 🔍
makepri dump -if resources.pri -of resources.xml -dt Detailed -o
```

### ⚠️ Use `-`, not `/`

Windows tools love `/option`, but on a Mac a leading `/` is the start of a path. Write `-cf`, not
`/cf`.

### Other small differences from `MakePri.exe`

- Messages show absolute paths with backslashes, Windows-style.
- Exit codes keep only their low 8 bits, because that's all macOS allows.
- The program is still called `makepri`, so existing scripts keep working.

## Testing 🧪

```sh
ctest --test-dir build --output-on-failure
```

The integration tests run the real tool and compare its console output, exit code and output
files with samples in `tests/data`, which were captured from the official `MakePri.exe`.

## Credits 🙌

MacPri stands on the shoulders of others:

- **[MakePri](https://github.com/trungnt2910/MakePri)** by Trung Nguyen, a cross-platform
  reimplementation of `MakePri.exe`. Trung built the `MrmIndexer` library, the command-line tool,
  the Win32 compatibility layer and the test suite. MacPri adapts all of that to macOS and drops
  the other platforms. Thank you! 💙
- **[MRT Core](https://github.com/microsoft/WindowsAppSDK/tree/main/dev/MRTCore)** from
  Microsoft's Windows App SDK, which defines the index format. The build downloads it and applies
  the patches in `patches/MRTCore`.

MacPri is not affiliated with or endorsed by Microsoft. It's MIT licensed; see
[LICENSE.md](LICENSE.md).
