---
name: xcdl
description: 'How xcdl-package.jsonc and the xcdl-*.jsonc files of the tests are used in the µTest++ Testing Framework project: which of their properties affect the generated CMakeLists.txt and meson.build files, and why a commented-out defaultDefine does not mean that a macro is disabled. Use when the user asks about xcdl or xcdl-package.jsonc, or when adding, removing, or renaming a source file, a public include folder, a compiler or linker option, or a dependency, or when a macro documented in xcdl-package.jsonc is discussed.'
argument-hint: 'Optional: the change to make to xcdl-package.jsonc, or the property or macro in question'
---

<!--
DO NOT EDIT! Automatically generated from template file:
npm-packages-helper/templates/common/.github/skills/_micro-os-plus/xcdl/SKILL-liquid.md;
put the project rules in .github/skills/project.md (all the skills) or
in .github/skills/xcdl/project.md (this skill only);
see .github/skills/README.md.
-->

# xcdl — µTest++ Testing Framework

## When to Use

- A source file, a public include folder, a compiler or linker
  option, or a dependency is added, removed, or renamed, and
  `xcdl-package.jsonc`, or the `xcdl-*.jsonc` file of a
  test, must be updated.
- The user asks what a property of `xcdl-*.jsonc` does, or why the
  top-level `CMakeLists.txt` or `meson.build` contain a given entry.
- A macro listed in `xcdl-*.jsonc` (a `defaultDefine`) is discussed,
  for example to decide whether it is enabled.

Read the project facts first: `.github/skills/project-defaults.md` (the
defaults), `.github/skills/project.md` (the differences of the project),
and `project.md` in this folder, if it exists. A heading that is absent
from `project.md` keeps the default; where the files disagree, the later
one in this list takes precedence, and all of them take precedence over
this file.

## Current Status

The `xcdl` tool is not yet available; `xcdl-*.jsonc` is used only
to generate the top-level and tests CMake and Meson files, with:

```sh
xpm run xcdl-export
xpm run cmake-format
```

Both are xpm actions, in the `xpack.actions` of the top `package.json`.
The exported CMake files are not formatted, so always run the second
action after the first. The files to export are selected by the
`xcdlExportPatterns` property of `maintenance/config/top-templates.json`.
The same action exports the top-level files and those of the tests;
there is no separate action in `tests/package.json`.

## Manual edits

The generated top-level `CMakeLists.txt` and `meson.build` must not be
edited by hand; change `xcdl-*.jsonc` and run the command again.
The same applies to the generated files in the tests `sources` folders.

## Properties

The properties of the `xcdl-*.jsonc` files that affect the generated
files are the same for `xcdl-package.jsonc` and for the files of
the tests:

- `publicIncludeFolders`, `sourceFiles`, `dependencies`, and `alias`;
- `privateIncludeFolders` (only in the CMake files);
- `publicDefines` and `privateDefines`;
- `publicCompilerOptions` and `privateCompilerOptions`, each a map of
  categories (`target`, `optimisations`, `warnings`, `debugging`,
  `miscellaneous`, and `linker`) with arrays of strings; the `linker`
  options go to the link options, the others to the compiler options;
  the `remove` category is accepted, but not used, and any other
  category is an error; the plain array of strings is deprecated, and
  must not be used in new files;
- `publicLinkerScripts`, an array of linker script paths, relative to
  the folder of the xcdl file; each is passed to the linker with `-T`,
  in the given order, and added to `INTERFACE_LINK_DEPENDS`, so that a
  change of a script relinks the consumers (only in the CMake files).
  **The order is important:** a memory map must reach the linker before
  the sections which use its regions. Keep the order in the array, and in
  `dependencies`, list the component with the memory map before the one
  with the sections; the scripts of a component come before those of its
  dependencies. Do not make a sections component depend on a memory one;
- `cdlArtefacts`, which selects the static and object libraries (only in
  the CMake files); the `dependencies` of an artefact are the components
  whose sources are compiled into it, each together with its own
  dependencies; usually only the component itself (for example a
  platform, which brings the device, which brings the architecture);
- `description`, which is copied into a comment.

All the other properties (`generatedFile`, `activeIf`, `defaultValue`,
`implements`, and the commented-out `defaultDefine` entries) are
informative only. The exporter does not check the property names: a
property it does not read, for example `compilerOptions` written
instead of `publicCompilerOptions`, is ignored without any warning,
and its values do not reach the generated files.

In `cdlArtefacts`, the `fileName` of a static library sets the name of
the archive, but the `folderName` of an objects library is also
informative only: it is the folder intended for the object files, to be
used by the future `xcdl` tool. CMake cannot set this folder; it always
uses `CMakeFiles/<target>.dir`, in the binary folder of the target. Keep
the property in the definitions.

## Macros

No `*-defines.h` file is generated, so a commented-out `defaultDefine`
does not mean that the macro is disabled. Its name documents the macro
that the application must define itself, either in
`micro-os-plus/project-config.h` or in project-specific header files
(for example `micro-os-plus/startup-defines.h`).
