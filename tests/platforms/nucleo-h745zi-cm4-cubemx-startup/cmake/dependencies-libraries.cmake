# -----------------------------------------------------------------------------
# DO NOT EDIT! Automatically generated from template file:
# build-helper/templates/common/_micro-os-plus/tests/platforms/nucleo-h745zi-cm4-cubemx-startup/cmake/dependencies-libraries-liquid.cmake
#
# This file is part of the µOS++ project (https://micro-os-plus.github.io/).
# Copyright (c) 2022-2026 Liviu Ionescu. All rights reserved.
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose is hereby granted, under the terms of the MIT license.
#
# If a copy of the license was not distributed with this file, it can be
# obtained from https://opensource.org/licenses/mit.
#
# -----------------------------------------------------------------------------

# Define a list of libraries dependencies.

# -----------------------------------------------------------------------------

message (
  VERBOSE
  "Including 'tests/platforms/${PLATFORM_NAME}/cmake/dependencies-libraries.cmake'..."
)

# -----------------------------------------------------------------------------

# More libraries in addition to common ones (common-options, diag-trace,
# platform and semihosting). Included in `cmake/project-functions.cmake`.

set (xpack_dependencies_libraries #
     micro-os-plus::device-stm32h745zit6-cubemx-cm4-drivers-objects-library
)

# -----------------------------------------------------------------------------
