# softqd3d

softqd3d is QuickDraw 3D for the classic Mac OS. It is a fork of
[Quesa](https://github.com/jwwalker/Quesa), the open-source
implementation of the QuickDraw 3D API, at the last version that builds
for the classic Mac OS (July 2007). It draws with Apple OpenGL on
PowerPC and with [softgl](https://github.com/clang-retro/softgl) on 68k
Macs. clang-retro
compiles it with the classic Mac OS sysroot of
[mac-sdk](https://github.com/clang-retro/mac-sdk).

The `classic` branch has the classic Mac OS work. The `master` branch
follows Quesa.

## Quick start

    Development/Projects/Classic/test.sh ~/retro/macos-classic build

## Documentation

Refer to [docs/index.md](docs/index.md).

## License

BSD 3-Clause License, the license of Quesa. Refer to [LICENSE](LICENSE).
