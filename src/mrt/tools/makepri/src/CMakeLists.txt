set(MAKEPRI_TOOL_VERSION_REVISION "7705" CACHE STRING "MakePri executable revision")
string(REPLACE "." ";" MAKEPRI_WINDOWS_VERSION_COMPONENTS "${MAKEPRI_WINDOWS_VERSION}")
list(GET MAKEPRI_WINDOWS_VERSION_COMPONENTS 0 MAKEPRI_WINDOWS_VERSION_MAJOR)
list(GET MAKEPRI_WINDOWS_VERSION_COMPONENTS 1 MAKEPRI_WINDOWS_VERSION_MINOR)
list(GET MAKEPRI_WINDOWS_VERSION_COMPONENTS 2 MAKEPRI_WINDOWS_VERSION_BUILD)
configure_file(../res/ntverp.h.in "${CMAKE_CURRENT_BINARY_DIR}/ntverp.h" @ONLY)

makepri_add_library(
    makepri_makepricore
    STATIC
    FileOperations.cpp
    IndexOptions.cpp
    Log.cpp
    MakePriInternal.cpp
    MrmXml.cpp
    OptionsBase.cpp
    OutputOptions.cpp
    ParameterManager.cpp
)
add_library(makepri_resources_tools_makepri ALIAS makepri_makepricore)

target_link_libraries(
    makepri_makepricore
    PRIVATE #
        # Indexers
        makepri_embedfilesindexer
        makepri_folderindexer
        makepri_prifileindexer
        makepri_priinfoindexer
        makepri_resfilesindexer
        makepri_resjsonindexer
        makepri_resxindexer #
        # Other MRM deps
        makepri_langslib
        makepri_mrmbc
        makepri_mrmidxbase
        makepri_mrmstatus
        makepri_mrmruntimedlp #
        # Win32
        rpcrt4
        shlwapi
)

target_include_directories(makepri_makepricore PRIVATE ../res)

makepri_add_library(makepri_parameterparser OBJECT ParameterParser.cpp)
target_include_directories(makepri_parameterparser PRIVATE ../res)
target_link_libraries(makepri_parameterparser)

makepri_add_unicode_executable(makepri CIndexerTool.cpp $<TARGET_OBJECTS:makepri_parameterparser>)
target_include_directories(makepri BEFORE PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
target_include_directories(makepri PRIVATE ../res)
target_link_libraries(makepri PRIVATE makepri_makepricore ole32)
makepri_target_embed_resources(
    makepri
    ../res/IndexerTool.rc
    DEPENDS
    "${CMAKE_CURRENT_BINARY_DIR}/ntverp.h"
    ../res/makepri.manifest
    ../res/resource.h
)

install(TARGETS makepri)
