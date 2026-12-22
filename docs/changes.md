# Changes from Quesa

The `classic` branch starts at Quesa commit `883c9a0d`. These are the
changes:

| File | Change |
| --- | --- |
| `SDK/Includes/Quesa/Quesa.h` | Sets `QUESA_OS_MACINTOSH` when the compiler defines `macintosh` and not `__MACH__`. clang-retro defines `macintosh` for the classic Mac OS. |
| `Renderers/Common/GLUtils.c` | `GLGetProcAddress` finds the OpenGL functions through the Code Fragment Manager (`GetSharedLibrary` and `FindSymbol` on `OpenGLLibrary`). The classic build has no Core Foundation. |
| `E3Viewer.c`, `E3MacDrawContext.c` and the viewer headers | `<QuickDraw.h>` becomes `<Quickdraw.h>`, the name of the header in mac-sdk. |
| `Development/Projects/Classic/` | The build and test scripts, the file list, and the compatibility headers. |

## Compatibility headers

`Development/Projects/Classic/compat/` has these headers:

- `quesa-classic.h`: the compiler includes it before each source. It
  sets the macros that the CodeWarrior prefix files of Quesa set
  (`QUESA_OS_MACINTOSH`, `Q3_DEBUG` and others). It includes
  `<limits.h>`, `<algorithm>` and `<CarbonAccessors.h>`, which the
  sources use without an include.
- `CFBundle.h`, `CFString.h` and `CFURL.h`: empty stand-ins for the Core
  Foundation headers that some sources include. The classic build does
  not call Core Foundation.
