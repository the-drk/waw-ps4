#pragma once
// Stand-in World at War campaign layout sizes from runtime/guest_memory.h and
// tools/check_waw_xex.py (image ends at 0x84F30000, lookup table is 0x762D88).
// The real header is generated locally from the user's disc.
#define PPC_IMAGE_BASE 0x82000000ull
#define PPC_IMAGE_SIZE 0x02F30000ull
#define PPC_CODE_SIZE  0x003B16C4ull
