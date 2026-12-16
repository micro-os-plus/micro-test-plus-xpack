# -----------------------------------------------------------------------------
# DO NOT EDIT! Automatically generated from template file:
# tests/sources/unit/xcdl-test.jsonc
#
# This file is part of the µOS++ project (https://micro-os-plus.github.io/).
# Copyright (c) 2021-2026 Liviu Ionescu. All rights reserved.
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose is hereby granted, under the terms of the MIT license.
#
# If a copy of the license was not distributed with this file, it can be
# obtained from https://opensource.org/licenses/mit.
#
# -----------------------------------------------------------------------------

# This file is intended to be used by applications via:
#
# `add_subdirectory("tests/sources/unit")`
#
# This creates libraries that can be linked to a target with:
#
# ~~~
# target_link_libraries(your-target PUBLIC test::unit)
# ~~~

# -----------------------------------------------------------------------------

message (VERBOSE "Processing 'tests/sources/unit/'...")

# -----------------------------------------------------------------------------



if(CMAKE_VERSION VERSION_LESS 3.20)
  message(FATAL_ERROR
    "tests-tests requires CMake 3.20 or later;"
    "found ${CMAKE_VERSION}")
endif()

# -----------------------------------------------------------------------------

# https://cmake.org/cmake/help/v3.20/command/add_library.html?highlight=interface#interface-libraries
# Interface libraries are the main targets, which consumers (like embedded
# applications) link against. It defines the public API and properties of the
# library; sources are propagated to and compiled by each consumer.
#
# When the XCDL component requests them in `cdlArtefacts`, an objects library
# and/or a static library are also defined, each built independently from the
# same public and private parts, so that the sources are compiled once for all
# the consumers, with their private settings, which do not reach them.
#
# The objects and static libraries carry no configuration of their own (the
# target options, the application configuration headers); the consumer must
# provide it to each of them that it uses (for example by prepending the
# compile options common to all its targets).

# Visibility keywords: PRIVATE applies to the target itself; INTERFACE passes
# properties up to targets that link against it; PUBLIC does both.

# -----------------------------------------------------------------------------

# The source code for a single program with all the unit tests that can be linked together, for platforms with large memory.

# The XCDL definitions are split into two libraries, one public and one private.

# The public part: the definitions also needed by the consumers, and the
# public parts of the dependencies.
add_library (test-unit-public-interface INTERFACE EXCLUDE_FROM_ALL)

target_link_libraries (
  test-unit-public-interface
  INTERFACE "test-unit-checks-body-public-interface"
            "test-unit-combinations-body-public-interface"
            "test-unit-exceptions-body-public-interface"
            "test-unit-miscellaneous-body-public-interface"
)

# The private part: the sources, and the definitions used only to compile
# them.
add_library (test-unit-private-interface INTERFACE EXCLUDE_FROM_ALL)

target_sources (
  test-unit-private-interface
  INTERFACE "src/main.cpp"
)

# The full interface library: the public and the private parts, and the full
# interface libraries of the dependencies; the sources are compiled by each
# consumer.
add_library(test-unit-interface INTERFACE EXCLUDE_FROM_ALL)

target_link_libraries(test-unit-interface
  INTERFACE
    test-unit-public-interface
    test-unit-private-interface
)

target_link_libraries (
  test-unit-interface
  INTERFACE "test::unit-checks-body"
            "test::unit-combinations-body"
            "test::unit-exceptions-body"
            "test::unit-miscellaneous-body"
)

if (COMMAND xpack_display_target_lists)
  xpack_display_target_lists (test-unit-public-interface)
  xpack_display_target_lists (test-unit-private-interface)
  xpack_display_target_lists (test-unit-interface)
endif ()

# -----------------------------------------------------------------------------
# Alias.

# Export an alias target using namespaced syntax (Project::Target). This is the
# canonical pattern for consumption via target_link_libraries(), whether the
# dependency is added via add_subdirectory(), FetchContent, or an installed
# package via find_package(). Using "::" lets CMake detect an invalid or
# misspelled target name at configure time, rather than silently passing it
# through to the linker as a plain string or flag. Note: alias targets are
# read-only; properties must be set on the underlying target, not on the alias
# itself.
# https://cmake.org/cmake/help/v3.20/command/add_library.html#alias-libraries
add_library (
  test::unit ALIAS test-unit-interface
)
message (
  VERBOSE
  "> test::unit -> test-unit-interface"
)

# -----------------------------------------------------------------------------

