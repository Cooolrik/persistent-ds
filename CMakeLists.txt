cmake_minimum_required(VERSION 3.30)
project(pds VERSION 0.1.0 DESCRIPTION "Persistent Data Storage" LANGUAGES CXX)

option(PDS_BUILD_TESTS "Download GoogleTest and build the tests" ${PROJECT_IS_TOP_LEVEL})
option(PDS_BUILD_EXPERIMENT "Build the hand-written Mesh experiment in experiment/" ${PROJECT_IS_TOP_LEVEL})

# Hash libraries to build in. Hashes are stored as multihashes, so they name their algorithm.
# The hash used for new objects is chosen at run time, from the ones built in.
option(PDS_WITH_XXHASH "Build in the xxh3-128 hash (xxHash)" ON)
option(PDS_WITH_BLAKE3 "Build in the blake3 hash (BLAKE3)" ON)
if(NOT PDS_WITH_XXHASH AND NOT PDS_WITH_BLAKE3)
    message(FATAL_ERROR "PDS_WITH_XXHASH and PDS_WITH_BLAKE3 are both OFF, but pds needs at least one hash.")
endif()

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

# Show targets in folders in IDEs such as Visual Studio
set_property(GLOBAL PROPERTY USE_FOLDERS ON)

# Download GoogleTest, FlatBuffers and the hash libraries
include(cmake/Dependencies.cmake)

add_subdirectory(src/cpp)

if(PDS_BUILD_EXPERIMENT)
    add_subdirectory(experiment)
endif()
