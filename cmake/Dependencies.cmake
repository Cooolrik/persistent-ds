# Downloads the external libraries that pds uses.
#
# Each dependency is pinned to a release and checked with a SHA256 hash.
# To update one, change its URL and the hash of the new archive.
#
# Targets:
#   GTest::gtest_main          GoogleTest, only when PDS_BUILD_TESTS is on
#   flatbuffers::flatbuffers   FlatBuffers runtime library
#   flatbuffers::flatc         FlatBuffers schema compiler
#   xxHash::xxhash             xxHash, header-only, only when PDS_WITH_XXHASH is on
#   BLAKE3::blake3             BLAKE3, only when PDS_WITH_BLAKE3 is on

include_guard(GLOBAL)

include(FetchContent)

# GoogleTest, for the tests
if(PDS_BUILD_TESTS)
    enable_testing()

    FetchContent_Declare(googletest
        URL https://github.com/google/googletest/archive/refs/tags/v1.18.0.zip
        URL_HASH SHA256=63b9c77751a5b8f492486005f67533fdc58682b67476fcb91650be5958d5195a
        DOWNLOAD_EXTRACT_TIMESTAMP ON
    )

    # Use the same C runtime as pds on Windows, and never install GoogleTest
    set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
    set(INSTALL_GTEST OFF CACHE BOOL "" FORCE)

    FetchContent_MakeAvailable(googletest)

    set_target_properties(gtest gtest_main gmock gmock_main PROPERTIES FOLDER "external/googletest")
endif()

# FlatBuffers, for serializing stored data
FetchContent_Declare(flatbuffers
    URL https://github.com/google/flatbuffers/archive/refs/tags/v26.12.11.zip
    URL_HASH SHA256=7eefcb763e8bb200a92559334f6b508eb1635332a1caab9bc8f5aba94d438db7
    DOWNLOAD_EXTRACT_TIMESTAMP ON
)

# Build only the runtime library and the schema compiler, and never install them
set(FLATBUFFERS_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(FLATBUFFERS_BUILD_FLATHASH OFF CACHE BOOL "" FORCE)
set(FLATBUFFERS_INSTALL OFF CACHE BOOL "" FORCE)

FetchContent_MakeAvailable(flatbuffers)

# The same target names as the installed FlatBuffers package
add_library(flatbuffers::flatbuffers ALIAS flatbuffers)
add_executable(flatbuffers::flatc ALIAS flatc)

set_target_properties(flatbuffers flatc PROPERTIES FOLDER "external/flatbuffers")

# xxHash, for xxh3-128 hashes
if(PDS_WITH_XXHASH)
    # The archive has no CMakeLists.txt at its root, so this only downloads it.
    # Its own CMake files in build/cmake would force a Release build, so they are not used.
    FetchContent_Declare(xxhash
        URL https://github.com/Cyan4973/xxHash/archive/refs/tags/v0.8.4.zip
        URL_HASH SHA256=c027c7aaa62ea2608ba233bce5beb3f73c96455a3be039dd0c485cba4e740d0c
        DOWNLOAD_EXTRACT_TIMESTAMP ON
    )
    FetchContent_MakeAvailable(xxhash)

    # Use xxHash as a header-only library: XXH_INLINE_ALL compiles it into each user
    add_library(xxhash INTERFACE)
    add_library(xxHash::xxhash ALIAS xxhash)
    target_include_directories(xxhash SYSTEM INTERFACE "${xxhash_SOURCE_DIR}")
    target_compile_definitions(xxhash INTERFACE XXH_INLINE_ALL)
endif()

# BLAKE3, for blake3 hashes
if(PDS_WITH_BLAKE3)
    # BLAKE3 asks its users for a C standard, so C must be enabled in pds too
    enable_language(C)

    # The C implementation, with its CMake files in the c/ folder
    FetchContent_Declare(blake3
        URL https://github.com/BLAKE3-team/BLAKE3/archive/refs/tags/1.8.9.zip
        URL_HASH SHA256=ec0a7958a1b3cff84a1b70bde9e013c89a52ad0985c0c50471cd2d9255e402dc
        DOWNLOAD_EXTRACT_TIMESTAMP ON
        SOURCE_SUBDIR c
    )
    FetchContent_MakeAvailable(blake3)

    set_target_properties(blake3 PROPERTIES FOLDER "external/blake3")
endif()
