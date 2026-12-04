include(CTest)
include(GoogleTest)

function(makepri_add_test_executable target)
    makepri_add_executable(${target} ${ARGN})
    target_link_libraries(${target} PRIVATE GTest::gtest_main)
    gtest_discover_tests(${target} DISCOVERY_MODE PRE_TEST)
endfunction()

function(makepri_add_integration_test_executable target)
    add_executable(
        ${target}
        "${PROJECT_SOURCE_DIR}/tests/integration/IntegrationMain.cpp"
        "${PROJECT_SOURCE_DIR}/tests/integration/IntegrationTest.cpp"
        ${ARGN}
    )
    _makepri_target_add_warning_flags(${target})
    makepri_target_add_sanitizers(${target})
    target_link_libraries(${target} PRIVATE GTest::gtest uni-algo::uni-algo)

    set(
        integration_arguments
        --makepri-under-test
        "$<TARGET_FILE:makepri>"
        --makepri-input-root
        "${PROJECT_SOURCE_DIR}/tests/data/input"
        --makepri-output-root
        "${PROJECT_SOURCE_DIR}/tests/data/output"
    )
    list(
        APPEND
        integration_arguments
        --makepri-exit-code-bits
        8
        --makepri-forward-slash-compat
        --makepri-utf8
    )

    gtest_discover_tests(${target} DISCOVERY_MODE PRE_TEST EXTRA_ARGS ${integration_arguments})
endfunction()
