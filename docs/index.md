# softqd3d

softqd3d gives the QuickDraw 3D API on the classic Mac OS. The source is
Quesa at commit `883c9a0d` (July 2007). Later commits of Quesa remove
the classic Mac OS build ("Remove Classic", `af2f641c`) and need GLSL
shaders, which Apple OpenGL for Mac OS 9 does not have.

## Pages

- [Build and test](build.md): build the library with clang-retro and
  run the test.
- [Changes from Quesa](changes.md): the changes in this fork.

## Summary

| Item | Value |
| --- | --- |
| API | QuickDraw 3D 1.6, as Quesa 1.8 gives it |
| Headers | `Quesa*.h`, and `QD3D*.h` names for them |
| Library | `libsoftqd3d.a` (static) |
| CPU | PowerPC |
| Drawing | Apple OpenGL (`OpenGLLibrary`), through AGL |
| Renderers | The interactive renderer (OpenGL), the wireframe renderer, and the other renderers of Quesa 1.8 |
| Draw contexts | Pixmap (AGL off-screen) and Macintosh window (AGL drawable) |
| License | BSD 3-Clause (Quesa) |

The upstream documentation of Quesa is in `Documentation/`.
