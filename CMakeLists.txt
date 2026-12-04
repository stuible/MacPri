cmake_minimum_required(VERSION 3.28)

set(CMAKE_OSX_ARCHITECTURES "arm64" CACHE STRING "Architecture to build for")

project(makepri LANGUAGES C CXX)

if(NOT APPLE)
    message(FATAL_ERROR "MacPri builds on macOS only.")
endif()

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Release" CACHE STRING "Build type" FORCE)
endif()

set(CMAKE_CXX_STANDARD 23)

set(
    MAKEPRI_WINDOWS_VERSION
    "10.0.26100"
    CACHE
        STRING
        "Base Windows version used by MakePri components"
)

set(
    MAKEPRI_INCLUDE_DIRECTORIES
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/embedfiles/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/folder/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/prifile/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/priinfo/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/resfiles/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/resjson/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/fsi/resx/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/ibc/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/langs/common/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/mrm/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/mrm/mrmstatus/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/runtime/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/tools/jsonparser/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/tools/makepri/include"
    "${PROJECT_SOURCE_DIR}/src/mrt/tools/utilities/include"
)

include(cmake/Compat.cmake)

include(cmake/Sanitizers.cmake)
include(cmake/Resources.cmake)

include(cmake/Targets.cmake)

include(cmake/Testing.cmake)

include(cmake/ThirdParty.cmake)

add_subdirectory(src)

if(BUILD_TESTING)
    add_subdirectory(tests)
endif()
