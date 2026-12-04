# Compatibility targets remain isolated from the project target helpers. This module owns the
# Win32 implementations and injects platform compatibility into targets created elsewhere.

set(MAKEPRI_COMPAT_SOURCE_DIR "${PROJECT_SOURCE_DIR}/compat")
add_subdirectory("${MAKEPRI_COMPAT_SOURCE_DIR}")

function(makepri_target_add_compat target)
    target_compile_options(${target} PRIVATE -fshort-wchar)
    target_include_directories(
        ${target}
        SYSTEM
        BEFORE
        PRIVATE "${MAKEPRI_COMPAT_SOURCE_DIR}/win32/include"
    )

    get_target_property(target_type ${target} TYPE)
    if(target_type STREQUAL "EXECUTABLE")
        # The UTF-16 replacements for libSystem's wide-character functions must be linked whole,
        # so that no call binds to the 4-byte wchar_t versions.
        target_link_libraries(${target} PRIVATE "$<LINK_LIBRARY:WHOLE_ARCHIVE,compat_wchar>")
        # Export nothing else. An exported weak std::basic_string<wchar_t> would let dyld hand
        # the 2-byte instantiation to system libraries.
        target_link_options(${target} PRIVATE "LINKER:-exported_symbol,__mh_execute_header")
    endif()
endfunction()

function(makepri_add_unicode_compat target)
    target_sources(${target} PRIVATE "${MAKEPRI_COMPAT_SOURCE_DIR}/wchar/src/main.cpp")
    target_link_libraries(${target} PRIVATE uni-algo::uni-algo)
endfunction()
