# MakePri

[![Discord Invite][2]][1]

Cross-platform `MakePri`.

## Overview

MakePri is a cross-platform, drop-in replacement for Microsoft's `MakePri.exe`.

It reuses Microsoft's open-source
[MRT Core](https://github.com/Microsoft/WindowsAppSDK/tree/main/dev/MRTCore) and reimplements
the missing `MrmIndexer` and `MakePri` CLI components.

> **DISCLAIMER**
>
> This is **NOT** an official build from Microsoft. For official `MakePri.exe` builds, download the
> [Windows SDK](https://www.nuget.org/profiles/WindowsSDK).

This package provides native binaries for:

- Windows x86, x64, ARM, and ARM64.
- Linux x64 and ARM64.

## Installation

Install MakePri as a global
[.NET tool](https://learn.microsoft.com/en-us/dotnet/core/tools/global-tools):

```shell
dotnet tool install --global MakePri
```

For Debug builds with additional symbols and runtime checks, use the
[`MakePri.Debug`](https://www.nuget.org/packages/MakePri.Debug) package.

```cmd
dotnet tool install --global MakePri.Debug
```

## Usage

Run `makepri help` to see the available commands.

For more details, check the official [MakePri.exe][3] documentation.

[3]: https://learn.microsoft.com/en-us/windows/uwp/app-resources/makepri-exe-command-options

## Community

This package is part of [Project Reality][1].

Need help using this project? Join us on [Discord][1].

[1]: https://reality.trungnt2910.com/discord
[2]: https://img.shields.io/discord/1185622479436251227?logo=discord&logoColor=white&label=Discord&labelColor=%235865F2
