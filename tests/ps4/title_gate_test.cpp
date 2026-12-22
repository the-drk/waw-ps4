// Asset-free check of runtime/ps4/title_gate.h: which game a PS4 package is.
//
// Modern Warfare 3 must keep exactly the paths, names and hooks it shipped
// with (its alpha packages keep their caches and saves under /data/mw3-ps4).
// World at War builds on MW3_TITLE as well, so it must get a data folder of
// its own and must NOT get the hooks that name Modern Warfare 3's guest
// addresses. Built three times (EXPECT_MW3, EXPECT_WAW, EXPECT_MW3_MP).
#include "ps4/title_gate.h"

#include <cstdio>
#include <cstring>

namespace
{
    int failures = 0;
    void Check(bool ok, const char* what)
    {
        if (ok) return;
        std::fprintf(stderr, "FAIL: %s\n", what);
        ++failures;
    }
    bool Same(const char* a, const char* b) { return std::strcmp(a, b) == 0; }
}

int main()
{
#if defined(EXPECT_WAW)
    Check(Same(PS4_DATA_ROOT, "/data/waw-ps4"), "WaW keeps its data under /data/waw-ps4");
    Check(Same(PS4_LOG_NAME, "waw-boot.log"), "WaW log name");
    Check(Same(PS4_APP_NAME, "waw_ps4_boot"), "WaW app name");
    Check(Same(PS4_GAME_LABEL, "WaW"), "WaW trace label");
    Check(Same(PS4_THREAD_PREFIX, "waw"), "WaW thread prefix");
#ifdef PS4_MW3_CAMPAIGN_HOOKS
    Check(false, "WaW must not get MW3's campaign hooks (they name MW3 guest addresses)");
#endif
#elif defined(EXPECT_MW3)
    // The exact strings the published alpha uses: a change here moves the
    // player's game files, caches and logs.
    Check(Same(PS4_DATA_ROOT, "/data/mw3-ps4"), "MW3 data root unchanged");
    Check(Same(PS4_LOG_NAME, "mw3-boot.log"), "MW3 log name unchanged");
    Check(Same(PS4_APP_NAME, "mw3_ps4_boot"), "MW3 app name unchanged");
    Check(Same(PS4_GAME_LABEL, "MW3"), "MW3 trace label unchanged");
    Check(Same(PS4_THREAD_PREFIX, "mw3"), "MW3 thread prefix unchanged");
#ifndef PS4_MW3_CAMPAIGN_HOOKS
    Check(false, "MW3 campaign must keep its guest hooks");
#endif
#elif defined(EXPECT_MW3_MP)
    Check(Same(PS4_DATA_ROOT, "/data/mw3-ps4"), "MW3 multiplayer data root");
#ifdef PS4_MW3_CAMPAIGN_HOOKS
    Check(false, "the multiplayer executable is not the campaign the hooks were found in");
#endif
#else
#error "define EXPECT_MW3, EXPECT_WAW or EXPECT_MW3_MP"
#endif
    // Both packages can be installed together: their folders must differ.
    Check(std::strlen(PS4_DATA_ROOT) > 6 && std::strncmp(PS4_DATA_ROOT, "/data/", 6) == 0, "data root is under /data");
    // Adjacent-literal use, as the sources do it.
    static const char path[] = PS4_DATA_ROOT "/" PS4_LOG_NAME;
    Check(std::strstr(path, PS4_LOG_NAME) != nullptr, "root and log name concatenate");
    if (failures) return 1;
    std::puts("ps4 title gate: ok");
    return 0;
}
