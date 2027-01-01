# -----------------------------------------------------------------------------
# DO NOT EDIT! Automatically generated from xcdl file:
# xcdl-package.jsonc
#
# This file is part of the µOS++ project (https://micro-os-plus.github.io/).
# Copyright (c) 2021-2027 Liviu Ionescu. All rights reserved.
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
# `add_subdirectory("xpacks/@micro-os-plus/micro-test-plus")`
#
# This creates libraries that can be linked to a target with:
#
# ~~~
# target_link_libraries(your-target PUBLIC micro-os-plus::micro-test-plus)
# target_link_libraries(your-target PUBLIC micro-os-plus::micro-test-plus-static-library)
# target_link_libraries(your-target PUBLIC micro-os-plus::micro-test-plus-objects-library)
# ~~~

# -----------------------------------------------------------------------------

# To access the optional functions, include the
# `cmake/micro-os-plus-build-helper.cmake` file from the
# `@micro-os-plus/build-helper` package.

if (COMMAND xpack_get_package_name_and_version)
  xpack_get_package_name_and_version (
    "${CMAKE_CURRENT_SOURCE_DIR}/package.json"
  )
  message (
    VERBOSE
    "Processing xpm package ${PACKAGE_JSON_NAME}@${PACKAGE_JSON_VERSION}..."
  )
endif ()

# -----------------------------------------------------------------------------

if (CMAKE_VERSION VERSION_LESS 3.20)
  message (
    FATAL_ERROR "@micro-os-plus/micro-test-plus requires CMake 3.20 or later;"
                "found ${CMAKE_VERSION}"
  )
endif ()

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

# µTest++, a macro-free testing framework for embedded platforms.

# The XCDL definitions are split into two libraries, one public and one private.

# The public part: the definitions also needed by the consumers, and the
# public parts of the dependencies.
add_library (
  micro-os-plus-micro-test-plus-public-interface INTERFACE EXCLUDE_FROM_ALL
)

target_include_directories (
  micro-os-plus-micro-test-plus-public-interface INTERFACE "include"
)

# The private part: the sources, and the definitions used only to compile
# them.
add_library (
  micro-os-plus-micro-test-plus-private-interface INTERFACE EXCLUDE_FROM_ALL
)

target_sources (
  micro-os-plus-micro-test-plus-private-interface
  INTERFACE "src/runner.cpp"
            "src/runner-options.cpp"
            "src/counters.cpp"
            "src/check-result.cpp"
            "src/expression-formatter.cpp"
            "src/reporter.cpp"
            "src/reporter-human.cpp"
            "src/reporter-tap.cpp"
            "src/test.cpp"
            "src/stopwatch.cpp"
            "src/deprecated.cpp"
            "src/utility.cpp"
)

# The full interface library: the public and the private parts, and the full
# interface libraries of the dependencies; the sources are compiled by each
# consumer.
add_library (micro-os-plus-micro-test-plus-interface INTERFACE EXCLUDE_FROM_ALL)

target_link_libraries (
  micro-os-plus-micro-test-plus-interface
  INTERFACE micro-os-plus-micro-test-plus-public-interface
            micro-os-plus-micro-test-plus-private-interface
)

if (COMMAND xpack_display_target_lists)
  xpack_display_target_lists (micro-os-plus-micro-test-plus-public-interface)
  xpack_display_target_lists (micro-os-plus-micro-test-plus-private-interface)
  xpack_display_target_lists (micro-os-plus-micro-test-plus-interface)
endif ()

# -----------------------------------------------------------------------------
# Aliases.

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
  micro-os-plus::micro-test-plus-public ALIAS
  micro-os-plus-micro-test-plus-public-interface
)
message (
  VERBOSE
  "a> micro-os-plus::micro-test-plus-public -> micro-os-plus-micro-test-plus-public-interface"
)

add_library (
  micro-os-plus::micro-test-plus ALIAS micro-os-plus-micro-test-plus-interface
)
message (
  VERBOSE
  "a> micro-os-plus::micro-test-plus -> micro-os-plus-micro-test-plus-interface"
)

# -----------------------------------------------------------------------------

# https://cmake.org/cmake/help/v3.20/command/add_library.html?highlight=interface#object-libraries
# The objects library, requested in `cdlArtefacts`: it compiles the sources
# once, and shares the object files with all the consumers, instead of
# compiling them again for each one.
#
# The public part is linked PUBLIC, so that the consumers get the public
# definitions and the public parts of the dependencies. The full interface
# library is linked PRIVATE: its sources, and those of its dependencies, if
# any, are compiled into this library, and the private definitions apply only
# to them, after any options prepended by the consumer. The consumer must not
# link the dependencies again, since their sources are already here.
add_library (
  micro-os-plus-micro-test-plus-objects-library OBJECT EXCLUDE_FROM_ALL
)

target_link_libraries (
  micro-os-plus-micro-test-plus-objects-library
  PUBLIC micro-os-plus-micro-test-plus-public-interface
  PRIVATE "micro-os-plus::micro-test-plus"
)

# Propagate the object files to the consumers via INTERFACE_SOURCES, so that
# they are included in the final link even when this library is reached
# through a chain of interface libraries, for which CMake does not add the
# object files by itself.
target_sources (
  micro-os-plus-micro-test-plus-objects-library
  INTERFACE "$<TARGET_OBJECTS:micro-os-plus-micro-test-plus-objects-library>"
)

if (COMMAND xpack_display_target_lists)
  xpack_display_target_lists (micro-os-plus-micro-test-plus-objects-library)
endif ()

# -----------------------------------------------------------------------------
# Alias.

# https://cmake.org/cmake/help/v3.20/command/add_library.html#alias-libraries
add_library (
  micro-os-plus::micro-test-plus-objects-library ALIAS
  micro-os-plus-micro-test-plus-objects-library
)
message (
  VERBOSE
  "a> micro-os-plus::micro-test-plus-objects-library -> micro-os-plus-micro-test-plus-objects-library"
)

# -----------------------------------------------------------------------------

# https://cmake.org/cmake/help/v3.20/command/add_library.html?highlight=interface#normal-libraries
# The static library, requested in `cdlArtefacts`: an archive linked into each
# consumer, from which the linker takes only the members it needs. Since a
# member is taken only to resolve an undefined symbol, a strong definition in
# an archive may silently lose to a weak one already linked; prefer the
# objects library for the code that has weak symbols.
#
# The public part is linked PUBLIC, so that the consumers get the public
# definitions and the public parts of the dependencies. The consumer must not
# link the dependencies again, since their sources are already here.
add_library (
  micro-os-plus-micro-test-plus-static-library STATIC EXCLUDE_FROM_ALL
)

set_target_properties (
  micro-os-plus-micro-test-plus-static-library PROPERTIES OUTPUT_NAME
                                                          micro-test-plus
)

# The full interface library is linked PRIVATE: its sources, and those of its
# dependencies, if any, are compiled into this library, and the private
# definitions apply only to them, after any options prepended by the
# consumer. The sources are compiled here even when the objects library also
# exists, so that each library is configured by the consumer on its own
# target, independently of the other.
target_link_libraries (
  micro-os-plus-micro-test-plus-static-library
  PUBLIC micro-os-plus-micro-test-plus-public-interface
  PRIVATE "micro-os-plus::micro-test-plus"
)

if (COMMAND xpack_display_target_lists)
  xpack_display_target_lists (micro-os-plus-micro-test-plus-static-library)
endif ()

# -----------------------------------------------------------------------------
# Alias.

# https://cmake.org/cmake/help/v3.20/command/add_library.html#alias-libraries
add_library (
  micro-os-plus::micro-test-plus-static-library ALIAS
  micro-os-plus-micro-test-plus-static-library
)
message (
  VERBOSE
  "a> micro-os-plus::micro-test-plus-static-library -> micro-os-plus-micro-test-plus-static-library"
)

# -----------------------------------------------------------------------------
