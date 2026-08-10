if(MAKEPRI_ARCH STREQUAL "x86_64")
    set(MAKEPRI_RC_ARCH "AMD64")
elseif(MAKEPRI_ARCH STREQUAL "i686")
    set(MAKEPRI_RC_ARCH "IX86")
elseif(MAKEPRI_ARCH STREQUAL "aarch64")
    set(MAKEPRI_RC_ARCH "ARM64")
elseif(MAKEPRI_ARCH STREQUAL "armv7")
    set(MAKEPRI_RC_ARCH "ARM")
else()
    message(FATAL_ERROR "Unsupported resource compiler architecture: ${MAKEPRI_ARCH}")
endif()

if(NOT WIN32)
    string(REGEX MATCH "^[0-9]+" MAKEPRI_COMPILER_MAJOR "${CMAKE_CXX_COMPILER_VERSION}")
    find_program(MAKEPRI_LLVM_RC NAMES "llvm-rc-${MAKEPRI_COMPILER_MAJOR}" llvm-rc REQUIRED)
endif()

function(makepri_target_embed_resources target resource_file)
    cmake_parse_arguments(PARSE_ARGV 2 _makepri_resource "" "" "DEPENDS")
    if(_makepri_resource_UNPARSED_ARGUMENTS)
        message(
            FATAL_ERROR "Unsupported resource arguments: ${_makepri_resource_UNPARSED_ARGUMENTS}"
        )
    endif()
    cmake_path(ABSOLUTE_PATH resource_file NORMALIZE)
    list(APPEND _makepri_resource_DEPENDS "${MAKEPRI_COMPAT_SOURCE_DIR}/win32/include/common.ver")
    set(_makepri_resource_absolute_dependencies)
    foreach(_makepri_resource_dependency IN LISTS _makepri_resource_DEPENDS)
        cmake_path(
            ABSOLUTE_PATH
            _makepri_resource_dependency
            NORMALIZE
            OUTPUT_VARIABLE _makepri_resource_absolute_dependency
        )
        list(
            APPEND
            _makepri_resource_absolute_dependencies
            "${_makepri_resource_absolute_dependency}"
        )
    endforeach()
    set(_makepri_resource_DEPENDS ${_makepri_resource_absolute_dependencies})

    if(_makepri_resource_DEPENDS)
        set_property(
            SOURCE "${resource_file}"
            APPEND
            PROPERTY
                OBJECT_DEPENDS
                "${_makepri_resource_DEPENDS}"
        )
    endif()
    if(WIN32)
        target_sources(${target} PRIVATE "${resource_file}")
        return()
    endif()

    get_target_property(_makepri_resource_include_directories ${target} INCLUDE_DIRECTORIES)
    if(NOT _makepri_resource_include_directories)
        set(_makepri_resource_include_directories)
    endif()
    list(TRANSFORM _makepri_resource_include_directories PREPEND "/I")

    set(compiled_resource "${CMAKE_CURRENT_BINARY_DIR}/${target}.res")
    add_custom_command(
        OUTPUT "${compiled_resource}"
        COMMAND
            "${MAKEPRI_LLVM_RC}"
            /D_M_${MAKEPRI_RC_ARCH}
            "/FO${compiled_resource}"
            ${_makepri_resource_include_directories}
            "${resource_file}"
        DEPENDS
            "${resource_file}"
            ${_makepri_resource_DEPENDS}
        VERBATIM
    )

    set(embedded_source "${CMAKE_CURRENT_BINARY_DIR}/${target}_resources.cpp")
    file(
        CONFIGURE
        OUTPUT "${embedded_source}"
        CONTENT
            [=[
            #include <cstddef>
            #include <span>

            #include "internal/resources.h"

            namespace
            {
            const unsigned char ResourceData[] = {
            #if defined(__clang__)
            #pragma clang diagnostic push
            #pragma clang diagnostic ignored "-Wc23-extensions"
            #endif
            #embed "@compiled_resource@"
            #if defined(__clang__)
            #pragma clang diagnostic pop
            #endif
            };

            [[maybe_unused]] const bool ResourceRegistered = []
            {
                win32_compat::RegisterResourceData(std::span<const unsigned char>(ResourceData));
                return true;
            }();
            }
            ]=]
        @ONLY
    )
    add_custom_target(${target}_embedded_resource DEPENDS "${compiled_resource}")
    add_dependencies(compat_win32 ${target}_embedded_resource)
    target_sources(compat_win32 PRIVATE "${embedded_source}")
endfunction()
