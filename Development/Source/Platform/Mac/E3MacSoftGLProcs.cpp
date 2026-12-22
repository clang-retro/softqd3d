/*  NAME:
        E3MacSoftGLProcs.cpp

    DESCRIPTION:
        The extension functions of softgl, for the 68k build of softqd3d.
        The 68k build draws with softgl (clang-retro/softgl), a static
        library. There is no aglGetProcAddress and no Code Fragment
        Manager library to search. This file gives the addresses of the
        softgl functions that the OpenGL renderer asks for by name.

        This file does not include <gl.h>: the declarations below give
        only the names. The callers cast each address to its type.

    COPYRIGHT:
        Copyright (c) clang-retro contributors.

        Under the license of this source tree (BSD 3-Clause). Refer to
        the LICENSE file.
*/
#include "E3MacSoftGLProcs.h"

#include <string.h>

extern "C" {
void glActiveStencilFaceEXT();
void glActiveTexture();
void glActiveTextureARB();
void glBindBuffer();
void glBindBufferARB();
void glBindFramebufferEXT();
void glBindRenderbufferEXT();
void glBlendEquation();
void glBufferData();
void glBufferDataARB();
void glBufferSubData();
void glBufferSubDataARB();
void glCheckFramebufferStatusEXT();
void glClientActiveTexture();
void glClientActiveTextureARB();
void glDeleteBuffers();
void glDeleteBuffersARB();
void glDeleteFramebuffersEXT();
void glDeleteRenderbuffersEXT();
void glFramebufferRenderbufferEXT();
void glFramebufferTexture2DEXT();
void glGenBuffers();
void glGenBuffersARB();
void glGenFramebuffersEXT();
void glGenRenderbuffersEXT();
void glIsBuffer();
void glIsBufferARB();
void glRenderbufferStorageEXT();
void glStencilFuncSeparate();
void glStencilMaskSeparate();
void glStencilOpSeparate();
}

namespace {

// One function of softgl: its name and its address.
struct SoftGLProc
{
	const char*	name;
	void		(*proc)();
};

// The functions that the OpenGL renderer asks for and that softgl gives.
// The GLSL functions are not here: softgl has no GLSL.
const SoftGLProc	kProcs[] =
{
	{ "glActiveStencilFaceEXT", glActiveStencilFaceEXT },
	{ "glActiveTexture", glActiveTexture },
	{ "glActiveTextureARB", glActiveTextureARB },
	{ "glBindBuffer", glBindBuffer },
	{ "glBindBufferARB", glBindBufferARB },
	{ "glBindFramebufferEXT", glBindFramebufferEXT },
	{ "glBindRenderbufferEXT", glBindRenderbufferEXT },
	{ "glBlendEquation", glBlendEquation },
	{ "glBufferData", glBufferData },
	{ "glBufferDataARB", glBufferDataARB },
	{ "glBufferSubData", glBufferSubData },
	{ "glBufferSubDataARB", glBufferSubDataARB },
	{ "glCheckFramebufferStatusEXT", glCheckFramebufferStatusEXT },
	{ "glClientActiveTexture", glClientActiveTexture },
	{ "glClientActiveTextureARB", glClientActiveTextureARB },
	{ "glDeleteBuffers", glDeleteBuffers },
	{ "glDeleteBuffersARB", glDeleteBuffersARB },
	{ "glDeleteFramebuffersEXT", glDeleteFramebuffersEXT },
	{ "glDeleteRenderbuffersEXT", glDeleteRenderbuffersEXT },
	{ "glFramebufferRenderbufferEXT", glFramebufferRenderbufferEXT },
	{ "glFramebufferTexture2DEXT", glFramebufferTexture2DEXT },
	{ "glGenBuffers", glGenBuffers },
	{ "glGenBuffersARB", glGenBuffersARB },
	{ "glGenFramebuffersEXT", glGenFramebuffersEXT },
	{ "glGenRenderbuffersEXT", glGenRenderbuffersEXT },
	{ "glIsBuffer", glIsBuffer },
	{ "glIsBufferARB", glIsBufferARB },
	{ "glRenderbufferStorageEXT", glRenderbufferStorageEXT },
	{ "glStencilFuncSeparate", glStencilFuncSeparate },
	{ "glStencilMaskSeparate", glStencilMaskSeparate },
	{ "glStencilOpSeparate", glStencilOpSeparate },
};

}

// Gives the address of the softgl function with the name funcName, or
// NULL when softgl does not give that function.
void*	E3MacSoftGL_GetProcAddress( const char* funcName )
{
	if (funcName == NULL)
		return NULL;
	for (size_t i = 0; i < sizeof(kProcs) / sizeof(kProcs[0]); ++i)
	{
		if (strcmp( kProcs[i].name, funcName ) == 0)
			return (void*) kProcs[i].proc;
	}
	return NULL;
}
