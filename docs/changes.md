# Changes from Quesa

The `classic` branch starts at Quesa commit `883c9a0d`. These are the
changes:

| File | Change |
| --- | --- |
| `SDK/Includes/Quesa/Quesa.h` | Sets `QUESA_OS_MACINTOSH` when the compiler defines `macintosh` and not `__MACH__`. clang-retro defines `macintosh` for the classic Mac OS. |
| `Renderers/Common/GLUtils.c` | `GLGetProcAddress` finds the OpenGL functions through the Code Fragment Manager (`GetSharedLibrary` and `FindSymbol` on `OpenGLLibrary`). The classic build has no Core Foundation. |
| `E3Viewer.c`, `E3MacDrawContext.c` and the viewer headers | `<QuickDraw.h>` becomes `<Quickdraw.h>`, the name of the header in mac-sdk. |
| `SDK/Includes/Quesa/Quesa*.h` | Each header sets `#pragma options align=power` before its declarations and `#pragma options align=reset` after them. Quesa set the power alignment one time in `Quesa.h` and did not restore it, so the alignment also changed the structures of the program after the include. The QD3D structures keep the same layout. |
| `SDK/Includes/Quesa/QuesaRenderer.h` | When `RAVE.h` comes first (its guard is `__RAVE__`, or `__MV_RAVE__` in mac-sdk), the header does not declare the RAVE texture filter, vendor and engine constants. `RAVE.h` defines them as macros, and the two declarations cannot be in one program. `TQ3TextureFilter`, `TQ3RaveVendorID` and `TQ3RaveEngineID` are then 32-bit integer types. |
| `Development/Projects/Classic/` | The build and test scripts, the file lists, and the compatibility headers. |

These changes are for the 68k build:

| File | Change |
| --- | --- |
| `Renderers/Common/GLUtils.c` | Without the Code Fragment Manager (`TARGET_RT_MAC_CFM` is 0), `GLGetProcAddress` gives the softgl functions from the table of `E3MacSoftGLProcs.cpp`. |
| `Platform/Mac/E3MacSoftGLProcs.cpp`, `.h` | New. A table of the softgl extension functions that the OpenGL renderer asks for by name (frame buffer objects, buffer objects, separate stencil, multitexture and blend equation). softgl has no GLSL, so the GLSL functions are not in the table. |
| `Platform/Mac/E3MacSystem.c` | `E3MacSystem_LoadPlugins` does nothing on 68k, because there is no Code Fragment Manager to load plug-ins. |
| `Platform/Mac/E3MacDrawContext.c` | The Display Manager notification is registered only when `Gestalt` says that the Display Manager is present. Before System 7.5 a 68k Mac can be without it. |
| `Core/Viewer/E3Viewer.c` | On 68k, the viewer draws its buttons with `FrameRect` and `InvertRect`, because `DrawThemeButton` is for PowerPC only. |

## Compatibility headers

`Development/Projects/Classic/compat/` has these headers:

- `quesa-classic.h`: the compiler includes it before each source. It
  sets the macros that the CodeWarrior prefix files of Quesa set
  (`QUESA_OS_MACINTOSH`, `Q3_DEBUG` and others). It includes
  `<limits.h>`, `<algorithm>` and `<CarbonAccessors.h>`, which the
  sources use without an include. On 68k it also gives
  `GetWindowBounds` for the structure and content regions, from the
  window record, because Mac OS 8.5 gives it only in a PowerPC library.
- `CFBundle.h`, `CFString.h` and `CFURL.h`: empty stand-ins for the Core
  Foundation headers that some sources include. The classic build does
  not call Core Foundation.
