set(MAKEPRI_SANITIZER_FLAGS "")
if(CMAKE_BUILD_TYPE STREQUAL "Debug")
    list(APPEND MAKEPRI_SANITIZER_FLAGS -fsanitize=undefined)
endif()

function(makepri_target_add_sanitizers target)
    if(MAKEPRI_SANITIZER_FLAGS)
        target_compile_options(${target} PRIVATE ${MAKEPRI_SANITIZER_FLAGS})
        target_link_options(${target} PRIVATE ${MAKEPRI_SANITIZER_FLAGS})
    endif()
endfunction()

list(APPEND MAKEPRI_THIRD_PARTY_COMPILE_FLAGS ${MAKEPRI_SANITIZER_FLAGS})
