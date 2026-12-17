# First game target: real generated game code + shared runtime. Keep this
# separate from the desktop release/launcher build.
#
# PS4_GAME picks the game this package is: mw3 (the default, Modern Warfare 3's
# campaign) or waw (World at War's default.xex: the campaign and Nazi Zombies,
# docs/PS4-WAW.md). The input variables keep their MW3_PS4_* names so existing
# configure lines and CI keep working; for waw they name World at War's tree.
set(PS4_GAME "mw3" CACHE STRING "Game for this PS4 package: mw3 or waw")
set_property(CACHE PS4_GAME PROPERTY STRINGS mw3 waw)
if(PS4_GAME STREQUAL "mw3")
    set(PS4_GAME_LABEL "MW3")
    set(PS4_XEX_CHECK "${CMAKE_SOURCE_DIR}/tools/check_mw3_xex.py")
    set(PS4_TITLE_DEFINITIONS MW3_TITLE=1)
    set(PS4_TARGET mw3_ps4_boot)
elseif(PS4_GAME STREQUAL "waw")
    set(PS4_GAME_LABEL "World at War")
    set(PS4_XEX_CHECK "${CMAKE_SOURCE_DIR}/tools/check_waw_xex.py")
    # Built on the MW3 family's code like every other title (CMakeLists.txt),
    # with WAW_TITLE selecting World at War's blocks of runtime/title.h.
    set(PS4_TITLE_DEFINITIONS MW3_TITLE=1 WAW_TITLE=1)
    set(PS4_TARGET waw_ps4_boot)
else()
    message(FATAL_ERROR "PS4_GAME must be mw3 or waw, not '${PS4_GAME}'")
endif()
if(NOT CMAKE_CROSSCOMPILING OR NOT CMAKE_SYSTEM_PROCESSOR MATCHES "x86_64|AMD64")
    message(FATAL_ERROR "MW3_PS4_BOOT requires the ps4-kit cross toolchain")
endif()
if(NOT EXISTS "${PS4_KIT}/ps4-kit.cmake")
    message(FATAL_ERROR "Set PS4_KIT to the pinned ps4-kit checkout")
endif()
set(MW3_PS4_PPC_DIR "" CACHE PATH "Private generated campaign PPC directory (ppc_mw3, or ppc_waw for PS4_GAME=waw)")
set(MW3_PS4_XEX "" CACHE FILEPATH "Private campaign XEX used to generate the PPC tree")
set(MW3_PS4_SIMDE "" CACHE PATH "SIMDe checkout or include root")
foreach(input ppc_config.h ppc_context.h ppc_recomp_shared.h ppc_func_mapping.cpp kernel_imports.txt)
    if(NOT EXISTS "${MW3_PS4_PPC_DIR}/${input}")
        message(FATAL_ERROR "Missing ${MW3_PS4_PPC_DIR}/${input}; provide your locally generated ${PS4_GAME_LABEL} campaign tree")
    endif()
endforeach()
if(NOT EXISTS "${MW3_PS4_XEX}")
    message(FATAL_ERROR "MW3_PS4_XEX must name your supported ${PS4_GAME_LABEL} campaign default.xex")
endif()
find_package(Python3 REQUIRED COMPONENTS Interpreter)
execute_process(COMMAND "${Python3_EXECUTABLE}" "${PS4_XEX_CHECK}"
    "${MW3_PS4_XEX}" RESULT_VARIABLE checked)
if(NOT checked EQUAL 0)
    message(FATAL_ERROR "${PS4_GAME_LABEL} XEX validation failed")
endif()
if(EXISTS "${MW3_PS4_SIMDE}/simde-common.h")
    # The pinned recompiler vendors SIMDe without the enclosing simde/ folder.
    set(simde_headers "${MW3_PS4_SIMDE}")
elseif(EXISTS "${MW3_PS4_SIMDE}/simde/simde-common.h")
    set(simde_headers "${MW3_PS4_SIMDE}/simde")
else()
    message(FATAL_ERROR "MW3_PS4_SIMDE must contain simde-common.h or simde/simde-common.h")
endif()
include("${PS4_KIT}/ps4-kit.cmake")
option(MW3_PS4_RENDER "Enable experimental RADV/VideoOut game rendering" OFF)
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
add_compile_definitions(${PS4_TITLE_DEFINITIONS} MW2_DIAGNOSTICS=0 MW2_TRACE_INDIRECT=1)
add_compile_options(-march=btver2 -fwrapv -fno-omit-frame-pointer)
file(GLOB ppc_sources CONFIGURE_DEPENDS "${MW3_PS4_PPC_DIR}/ppc_recomp.*.cpp")
if(NOT ppc_sources)
    message(FATAL_ERROR "No generated PPC translation units in ${MW3_PS4_PPC_DIR}")
endif()
add_library(ppc_recomp STATIC ${ppc_sources} "${MW3_PS4_PPC_DIR}/ppc_func_mapping.cpp")
target_include_directories(ppc_recomp PUBLIC "${MW3_PS4_PPC_DIR}" "${MW3_PS4_SIMDE}" "${simde_headers}")
target_compile_options(ppc_recomp PRIVATE -w -include "${CMAKE_SOURCE_DIR}/runtime/mmio_hook.h")

file(GLOB sources CONFIGURE_DEPENDS
    "${CMAKE_SOURCE_DIR}/runtime/*.cpp" "${CMAKE_SOURCE_DIR}/runtime/kernel/*.cpp"
    "${CMAKE_SOURCE_DIR}/runtime/gpu/*.cpp" "${CMAKE_SOURCE_DIR}/runtime/gpu/vulkan/*.cpp"
    "${CMAKE_SOURCE_DIR}/runtime/apu/*.cpp" "${CMAKE_SOURCE_DIR}/runtime/install/*.cpp"
    "${CMAKE_SOURCE_DIR}/runtime/online/*.cpp")
foreach(replaced platform guest_memory crash)
    list(REMOVE_ITEM sources "${CMAKE_SOURCE_DIR}/runtime/${replaced}.cpp")
    list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/${replaced}_ps4.cpp")
endforeach()
# No desktop Steam client or Linux process namespaces exist on Orbis.
list(REMOVE_ITEM sources "${CMAKE_SOURCE_DIR}/runtime/online/steam.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/steam_unavailable.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/log_ps4.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/input_ps4.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/audio_ps4.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/speaker_probe.cpp")
list(APPEND sources "${CMAKE_SOURCE_DIR}/runtime/ps4/reload_speaker.cpp")
file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/generated")
set(boot_stubs "${CMAKE_BINARY_DIR}/generated/stubs_generated.cpp")
file(GLOB kernel_handlers CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/runtime/kernel/*.cpp")
add_custom_command(OUTPUT "${boot_stubs}"
    COMMAND "${Python3_EXECUTABLE}" "${CMAKE_SOURCE_DIR}/tools/gen_kernel_stubs.py"
        --imports "${MW3_PS4_PPC_DIR}/kernel_imports.txt" --output "${boot_stubs}"
    DEPENDS "${MW3_PS4_PPC_DIR}/kernel_imports.txt" ${kernel_handlers}
        "${CMAKE_SOURCE_DIR}/tools/gen_kernel_stubs.py" "${CMAKE_SOURCE_DIR}/tools/title.py"
    VERBATIM)
add_executable(${PS4_TARGET} ${sources} "${CMAKE_SOURCE_DIR}/launcher/disc.cpp"
    "${boot_stubs}" "${CMAKE_SOURCE_DIR}/runtime/ps4/boot_main.cpp")
file(SHA256 "${MW3_PS4_XEX}" xex_hash)
target_compile_definitions(${PS4_TARGET} PRIVATE MW3_PS4_BOOT=1
    MW2_XEX_SHA256_SP="${xex_hash}" MW2_XEX_SHA256_MP="unused-ps4-campaign-only"
    MW2_DISC_SHA256_SP="${xex_hash}" MW2_DISC_SHA256_MP="unused-ps4-campaign-only"
    MW2_RELEASE_TAG="" MW2_SHADER_BUILD="ps4-headless-boot")
file(MAKE_DIRECTORY "${CMAKE_BINARY_DIR}/generated")
# Campaign does not consume MP playlists; no fake game assets are loaded.
file(WRITE "${CMAKE_BINARY_DIR}/generated/playlists_data.h"
    "static const unsigned char kPlaylists[] = {0};\nstatic constexpr unsigned kPlaylistsSize = 1;\n")
target_include_directories(${PS4_TARGET} PRIVATE "${CMAKE_SOURCE_DIR}/runtime" "${CMAKE_BINARY_DIR}/generated")
# Some shared format helpers use Vulkan enums even with the device disabled.
# Only headers are consumed: never link the host Vulkan loader into this target.
find_path(MW3_PS4_VULKAN_HEADERS vulkan/vulkan.h
    HINTS "${PS4_SYSROOT}/include" "${PS4_MESA_SRC}/include")
if(NOT MW3_PS4_VULKAN_HEADERS)
    message(FATAL_ERROR "Install Vulkan headers in PS4_SYSROOT/include (no Vulkan library needed)")
endif()
target_include_directories(${PS4_TARGET} PRIVATE "${MW3_PS4_VULKAN_HEADERS}")
target_link_libraries(${PS4_TARGET} PRIVATE ppc_recomp)
add_subdirectory("${CMAKE_SOURCE_DIR}/third_party/ffmpeg-xenia" "${CMAKE_BINARY_DIR}/ffmpeg-xenia")
target_link_libraries(${PS4_TARGET} PRIVATE ffmpeg_xma)
target_link_libraries(${PS4_TARGET} PRIVATE ScePad SceUserService SceAudioOut)
ps4_kit_app(${PS4_TARGET})
if(MW3_PS4_RENDER)
    target_compile_definitions(${PS4_TARGET} PRIVATE MW2_HAVE_VULKAN=1 MW2_VULKAN_DYNAMIC=1 MW3_PS4_RENDER=1)
    target_compile_options(${PS4_TARGET} PRIVATE -include "${CMAKE_SOURCE_DIR}/runtime/gpu/vulkan/loader.h")
    ps4_kit_link_mesa(${PS4_TARGET})
endif()
foreach(fn getaddrinfo open close stat lstat mkdir rmdir unlink rename access getcwd chdir fchdir
    fstatat openat unlinkat fchmodat utimensat realpath readlink statvfs fstatvfs)
    target_link_options(${PS4_TARGET} PRIVATE "--undefined=${fn}")
endforeach()
