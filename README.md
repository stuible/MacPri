# MacPri

A native macOS build of `makepri`, the tool that creates and inspects the Windows resource
index (`resources.pri`) inside MSIX and Microsoft Store packages. It lets a Mac prepare a
Windows package without a Windows machine for the indexing step.

MacPri targets macOS on Apple Silicon only.

## Credits

MacPri is a fork of [MakePri](https://github.com/trungnt2910/MakePri) by Trung Nguyen, a
cross-platform reimplementation of `MakePri.exe`. Trung's project provides the `MrmIndexer`
library, the command line tool, the Win32 compatibility layer and the test suite. MacPri
adapts it to macOS and drops the other platforms.

The index format itself comes from Microsoft's
[MRT Core](https://github.com/microsoft/WindowsAppSDK/tree/main/dev/MRTCore), part of the
Windows App SDK. The build downloads it and applies the patches in `patches/MRTCore`.

MacPri is not affiliated with or endorsed by Microsoft. See [LICENSE.md](LICENSE.md).

## Building

Requirements:

- Xcode or the Command Line Tools (tested with Apple clang 21)
- `brew install cmake ninja llvm` (`llvm` supplies `llvm-rc`; it does not need to be on `PATH`)
- A case-insensitive file system, which is the macOS default
- Network access on the first configure, to download the dependencies

```sh
cmake -S . -B build -G Ninja
cmake --build build
```

The tool is written to `build/src/mrt/tools/makepri/src/makepri`. It depends only on
libraries that ship with macOS.

## Testing

```sh
ctest --test-dir build --output-on-failure
```

The integration tests run the built tool and compare its console output, exit code and
output files with samples in `tests/data`, which were captured from the official
`MakePri.exe`.

## Usage

The commands and options are those of `MakePri.exe`: `createconfig`, `new`, `versioned`,
`resourcepack`, `dump` and `help`.

**Write options with `-`, not `/`.** On macOS a leading `/` starts an absolute path.

```sh
makepri createconfig -cf priconfig.xml -dq en-US -pv 10.0.0 -o
makepri new -pr layout -cf priconfig.xml -mn layout/AppxManifest.xml -of resources.pri -o
makepri dump -if resources.pri -of resources.xml -dt Detailed -o
```

Other differences from `MakePri.exe`:

- Messages print absolute paths with backslashes.
- Exit codes are cut to their low 8 bits, as macOS requires.
- The program is still named `makepri`.
