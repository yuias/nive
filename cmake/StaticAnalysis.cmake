# cmake/StaticAnalysis.cmake
# Static analysis and code quality tools configuration

# clang-tidy runs only through the lint target, which reads compile_commands.json.
# CMAKE_CXX_CLANG_TIDY is not used: with MSVC, CMake invokes clang-tidy with
# --extra-arg-before=--driver-mode=cl and the compile command after "--", and in that
# form clang-tidy drops every /-style flag (/EHsc, /std:c++latest, ...).
find_program(CLANG_TIDY_EXE NAMES "clang-tidy")
if(CLANG_TIDY_EXE)
    message(STATUS "clang-tidy found: ${CLANG_TIDY_EXE}")
else()
    message(STATUS "clang-tidy not found, lint target disabled")
endif()

# Custom target for manual clang-format
find_program(CLANG_FORMAT_EXE NAMES "clang-format")
if(CLANG_FORMAT_EXE)
    message(STATUS "clang-format found: ${CLANG_FORMAT_EXE}")

    # Find all source files
    file(GLOB_RECURSE ALL_SOURCE_FILES
        ${CMAKE_SOURCE_DIR}/src/*.cpp
        ${CMAKE_SOURCE_DIR}/src/*.hpp
        ${CMAKE_SOURCE_DIR}/include/*.h
        ${CMAKE_SOURCE_DIR}/include/*.hpp
        ${CMAKE_SOURCE_DIR}/tests/*.cpp
    )

    add_custom_target(format
        COMMAND ${CLANG_FORMAT_EXE} -i ${ALL_SOURCE_FILES}
        WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
        COMMENT "Running clang-format on all source files"
        VERBATIM
    )

    add_custom_target(format-check
        COMMAND ${CLANG_FORMAT_EXE} --dry-run --Werror ${ALL_SOURCE_FILES}
        WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
        COMMENT "Checking code formatting"
        VERBATIM
    )
else()
    message(STATUS "clang-format not found, format targets disabled")
endif()

# Custom target for manual clang-tidy
if(CLANG_TIDY_EXE)
    # Translation units only: headers are checked through HeaderFilterRegex when a .cpp
    # includes them. Passing a header directly makes clang-tidy guess its compile command,
    # and the guessed command treats ExtraArgs as input files.
    file(GLOB_RECURSE LINT_SOURCE_FILES
        ${CMAKE_SOURCE_DIR}/src/*.cpp
        ${CMAKE_SOURCE_DIR}/tests/*.cpp
    )

    add_custom_target(lint
        COMMAND ${CLANG_TIDY_EXE}
            -p ${CMAKE_BINARY_DIR}
            --config-file=${CMAKE_SOURCE_DIR}/.clang-tidy
            ${LINT_SOURCE_FILES}
        WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
        COMMENT "Running clang-tidy"
        VERBATIM
    )
endif()
