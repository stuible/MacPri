find_package(Git REQUIRED)

function(_makepri_git output_variable)
    execute_process(
        COMMAND
            "${GIT_EXECUTABLE}"
            ${ARGN}
        WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
        RESULT_VARIABLE result
        OUTPUT_VARIABLE output
        ERROR_VARIABLE error
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )

    if(NOT result EQUAL 0)
        string(STRIP "${error}" error)
        message(FATAL_ERROR "Git failed while generating NuGet metadata: ${error}")
    endif()

    set(${output_variable} "${output}" PARENT_SCOPE)
endfunction()

if(WIN32)
    set(MAKEPRI_NUGET_OS "win")
elseif(LINUX)
    set(MAKEPRI_NUGET_OS "linux")
else()
    message(FATAL_ERROR "NuGet packaging is unsupported on ${CMAKE_SYSTEM_NAME}")
endif()

if(MAKEPRI_ARCH STREQUAL "x86_64")
    set(MAKEPRI_NUGET_ARCH "x64")
elseif(MAKEPRI_ARCH STREQUAL "i686")
    set(MAKEPRI_NUGET_ARCH "x86")
elseif(MAKEPRI_ARCH STREQUAL "aarch64")
    set(MAKEPRI_NUGET_ARCH "arm64")
elseif(MAKEPRI_ARCH STREQUAL "armv7")
    set(MAKEPRI_NUGET_ARCH "arm32")
else()
    message(FATAL_ERROR "NuGet packaging is unsupported for ${MAKEPRI_COMPILER_TARGET}")
endif()

set(MAKEPRI_NUGET_ENTRY_POINT "makepri${CMAKE_EXECUTABLE_SUFFIX}")
set(MAKEPRI_NUGET_RID "${MAKEPRI_NUGET_OS}-${MAKEPRI_NUGET_ARCH}")
set(MAKEPRI_NUGET_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/makepri.nuspec")
set(MAKEPRI_NUGET_INSTALL_DIRECTORY "nuget")
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    set(MAKEPRI_NUGET_PACKAGE_ID "MakePri.Debug")
else()
    set(MAKEPRI_NUGET_PACKAGE_ID "MakePri")
endif()

execute_process(
    COMMAND
        "${GIT_EXECUTABLE}"
        rev-parse
        --verify
        master
    WORKING_DIRECTORY "${PROJECT_SOURCE_DIR}"
    RESULT_VARIABLE master_result
    OUTPUT_QUIET
    ERROR_QUIET
)

if(master_result EQUAL 0)
    set(MAKEPRI_NUGET_MASTER master)
else()
    set(MAKEPRI_NUGET_MASTER refs/remotes/origin/master)
endif()

_makepri_git(MAKEPRI_NUGET_REVISION rev-list --count ${MAKEPRI_NUGET_MASTER})
_makepri_git(MAKEPRI_NUGET_COMMIT rev-parse HEAD)
_makepri_git(MAKEPRI_NUGET_ORIGIN remote get-url origin)

string(TIMESTAMP MAKEPRI_NUGET_YEAR "%Y")
if(MAKEPRI_NUGET_YEAR STREQUAL "2026")
    set(MAKEPRI_NUGET_COPYRIGHT_YEARS "2026")
else()
    set(MAKEPRI_NUGET_COPYRIGHT_YEARS "2026-${MAKEPRI_NUGET_YEAR}")
endif()

set(MAKEPRI_NUGET_VERSION "${MAKEPRI_WINDOWS_VERSION}.${MAKEPRI_NUGET_REVISION}")
configure_file(makepri.nuspec.in makepri.nuspec @ONLY)
configure_file(DotnetToolSettings.xml.in DotnetToolSettings.xml @ONLY)

install(FILES "${MAKEPRI_NUGET_OUTPUT}" DESTINATION "${MAKEPRI_NUGET_INSTALL_DIRECTORY}")
install(FILES "${PROJECT_SOURCE_DIR}/LICENSE.md" DESTINATION "${MAKEPRI_NUGET_INSTALL_DIRECTORY}")
install(
    FILES "${CMAKE_CURRENT_SOURCE_DIR}/README.md"
    DESTINATION "${MAKEPRI_NUGET_INSTALL_DIRECTORY}"
)
set(
    MAKEPRI_NUGET_FILES
    "$<TARGET_FILE:makepri>"
    "${CMAKE_CURRENT_BINARY_DIR}/DotnetToolSettings.xml"
)
set(
    MAKEPRI_NUGET_TOOLS_DIRECTORY
    "${MAKEPRI_NUGET_INSTALL_DIRECTORY}/tools/any/${MAKEPRI_NUGET_RID}"
)
install(FILES ${MAKEPRI_NUGET_FILES} DESTINATION "${MAKEPRI_NUGET_TOOLS_DIRECTORY}")
makepri_target_install_pdb(makepri "${MAKEPRI_NUGET_TOOLS_DIRECTORY}")
makepri_install_sanitizers("${MAKEPRI_NUGET_TOOLS_DIRECTORY}")
