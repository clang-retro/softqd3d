/*  NAME:
        E3MacSoftGLProcs.h

    DESCRIPTION:
        The extension functions of softgl, for the 68k build of softqd3d.

    COPYRIGHT:
        Copyright (c) clang-retro contributors.

        Under the license of this source tree (BSD 3-Clause). Refer to
        the LICENSE file.
*/
#ifndef E3MACSOFTGLPROCS_HDR
#define E3MACSOFTGLPROCS_HDR

#ifdef __cplusplus
extern "C" {
#endif

// Gives the address of the softgl function with the name funcName, or
// NULL when softgl does not give that function.
void*	E3MacSoftGL_GetProcAddress( const char* funcName );

#ifdef __cplusplus
}
#endif

#endif
