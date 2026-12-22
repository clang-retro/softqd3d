/* quesa-classic.h - included before each Quesa source in the build for
 * the classic Mac OS with clang and mac-sdk. It sets what Quesa's
 * CodeWarrior prefix files set, and gives the few names that Apple's
 * Universal Interfaces had and mac-sdk does not. */
#ifndef QUESA_CLASSIC_H
#define QUESA_CLASSIC_H
#define QUESA_OS_MACINTOSH 1
#define Q3_EXPORT_SYMBOLS 1
#define Q3_DEBUG 0
#define Q3_PROFILE 0
#define ACCESSOR_CALLS_ARE_FUNCTIONS 1
/* The error that the old Viewer calls give for a failure. QD3D did not
 * document one; this is a stand-in. */
#ifndef kGeneralFailureErr
#define kGeneralFailureErr (-1)
#endif
/* Quesa uses ULONG_MAX and others without <limits.h>; CodeWarrior's
 * prefix gave them. */
#include <limits.h>
/* QOShadowMarker.cpp calls std::fill without <algorithm>; libstdc++'s
 * other headers include it, and libc++'s do not. */
#ifdef __cplusplus
#include <algorithm>
#endif
/* Quesa uses the Carbon accessor functions also in its classic build. */
#include <CarbonAccessors.h>
#if !TARGET_RT_MAC_CFM
/* The 68k build. Mac OS 8.5 gives GetWindowBounds only in the PowerPC
 * library WindowsLib. This version gets the bounds of the structure
 * region or the content region from the window record, in global
 * coordinates. For other regions, it gives an empty rectangle and
 * paramErr. */
#include <MacWindows.h>
static inline OSStatus QuesaClassic_GetWindowBounds(WindowRef window,
                                                    WindowRegionCode regionCode,
                                                    Rect *globalBounds)
{
    WindowPeek peek = (WindowPeek)window;
    RgnHandle rgn = NULL;
    if (regionCode == kWindowStructureRgn)
        rgn = peek->strucRgn;
    else if (regionCode == kWindowContentRgn)
        rgn = peek->contRgn;
    if (rgn == NULL || *rgn == NULL) {
        SetRect(globalBounds, 0, 0, 0, 0);
        return paramErr;
    }
    *globalBounds = (**rgn).rgnBBox;
    return noErr;
}
#define GetWindowBounds QuesaClassic_GetWindowBounds
#endif
#endif
