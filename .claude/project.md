# Project Rules — µTest++ Testing Framework

This file is owned by the project; it was created from the template
`npm-packages-helper/templates/first-time/.claude/project-liquid.md`
and is never regenerated.

`CLAUDE.md` imports this file. Put here only the rules for this
project; the rules common to all projects are generated into
`CLAUDE.md` and are changed in the `npm-packages-helper` templates.
Where a rule here contradicts `CLAUDE.md`, the rule here applies.

## Project Overview

µTest++ is a macro-free C++20 testing framework with a small memory
footprint, primarily intended for unit tests on embedded platforms, but
also usable in general C++ projects. It is part of the µOS++ project family
(<https://micro-os-plus.github.io/>). Its model (suites, nested test cases,
`t.test()` and `t.expect()`, and TAP results) follows node-tap, and its
function comparators (`eq()`, `lt()`, ...) were inspired by Boost UT; the
Boost UT style literals and operators are kept only as deprecated features.
It runs on constrained embedded targets (bare-metal Cortex-M/A, RISC-V) as
well as on native Linux/macOS/Windows builds. Requires C++20.

This is a source **library** xpm package, not an application: the top-level
folder builds the library and exposes it via CMake/meson/xPack (xcdl)
integration; a separate `tests/` sub-project builds and runs sample
programs against it on many toolchains and platforms.

## Repository Layout

- `include/micro-os-plus/micro-test-plus.h` — single public entry header;
  users include only this file.
- `include/micro-os-plus/micro-test-plus/*.h` — public headers, one per
  concern (`runner.h`, `runner-options.h`, `test.h`, `reporter.h`,
  `reporter-human.h`, `reporter-tap.h`, `check-result.h`,
  `function-comparators.h`, `expression-formatter.h`, `reflection.h`,
  `extension.h`, `stopwatch.h`, `counters.h`, `math.h`,
  `utility.h`, `exceptions.h`, `detail.h`, and `deprecated.h`, which
  groups the deprecated
  definitions that are not class members, including the operators, the
  literals, and the value wrappers).
- `include/micro-os-plus/micro-test-plus/inlines/*.h` — inline/template
  definitions for the above headers (kept separate from the declarations).
- `src/*.cpp` — non-inline definitions, one file per header of the same
  name (e.g. `runner.h` ↔ `src/runner.cpp`).
- `tests/` — a **separate npm/xpm sub-project** (own `package.json`) that
  builds and runs sample test programs against the library across many
  toolchains and platforms; see "Testing" below.
- `website/` — Docusaurus-based project documentation/guides.
- `.claude/skills/` — the agent skills, shared with Copilot through the
  `.github/skills` symlink; see `.github/skills/README.md`.
- `maintenance/` — the resources that are not published with the
  package (see "Folder Structure" in `CLAUDE.md`): `config/` (including
  `.prettierignore` and `top-templates.json`), `scripts/` (the `.mjs`
  scripts behind the top-level `xpm run clang-format`, `cmake-format`,
  `jsonc-format`, and `xcdl-export` actions, plus their Liquid
  `templates/`), and `docs/`.
- `xcdl-package.jsonc`, `CMakeLists.txt`, `meson.build` — build-system
  integration for consumers (xCDL/xpm, CMake, meson).

## Architecture

The public API lives in the `micro_os_plus::micro_test_plus` namespace
(usually aliased as `mt`) and in four of its sub-namespaces:

- the top namespace: the runner (`runner`, with `runner_options`
  (`runner-options.h`, which also defines `verbosity`, `reporter_kind`,
  and `colour_mode`; the command line it was parsed from is private,
  read with `arguments()`); `static_runner` is a deprecated alias), the
  test hierarchy (`test_case`, `suite`, `static_suite`, `top_suite`,
  and `located_name`, the name parameter of the functions that create
  them, which captures the source location), `counters`, the function
  comparators
  (`eq()`, `ne()`, `gt()`, `ge()`, `lt()`, `le()`, `approx()`,
  `negate()`, `all_of()`, `any_of()`), `throws()` and `nothrow()` (with
  exceptions), the deprecated value wrappers (`to_i`, `to_f`, ...,
  `to_t<T>`, and `approx (value, epsilon)`), and `expression_formatter`
  (an alias of `detail::expression_formatter`, for the `operator<<` of
  the application types);
- `literals` (deprecated) — the user-defined literals (`42_i`, `1.5_d`,
  `"..."_b`);
- `operators` (deprecated) — the comparison and logical operators,
  enabled with `using namespace mt::operators`;
- `utility` — `extract_file_name()`, `is_match()`, and `split()`;
- `extension` — what the applications use to write their own
  comparators, predicates, operators, and helpers that report their
  operands as the built-in ones do: the expression templates
  `compare_op` and `predicate_op`, parametrised by an application tag
  with `symbol` and `apply()` (using-declarations of the `detail`
  templates, at the end of `detail.h`, which also has the concept
  `approx_operand`), and the concepts `is_op`, `any_op`, `checkable`,
  `printable`, `compare_tag`, and `predicate_tag` (`extension.h`, which
  also has `has_epsilon`, available only with the deprecated
  functionality, since only the deprecated wrappers have a tolerance).
  It is deliberately a
  separate namespace, so that `using namespace mt` does not bring its
  generic names into the application code.

`reflection::source_location` appears in the public signatures (as a
defaulted parameter), but users rarely name it. Everything in `detail`
(including `detail::math`, the reporters, `check_result`, the value
wrapper templates of `deprecated.h`, the concepts `has_value`,
`container_like`, `string_like`, and `formattable_range`, defined in
`extension.h`, and the concept `comparable`, which constrains the
comparators, in `inlines/detail-inlines.h`) is internal; the applications
must not need to name it. The deprecated `type_traits` namespace keeps
the v5.0.1 concepts, including `has_npos` and `has_value` with their
v5.0.1 definitions, which the framework no longer uses.

- `runner` (in `runner.h`, defined in `src/runner.cpp`) is the top-level
  test session driver: it owns the tree of suites/tests, tracks pass/fail
  totals (`counters.h`), timings (`stopwatch.h`), and drives a
  `reporter` to print progress and the final summary. It also runs the
  `static_suite` objects that refer to it, which are kept in an
  intrusive list sorted by name, with a `constinit` head pointer
  (`static_suite::first_`), independent of the runner object, so they
  may be constructed before it. `static_runner` is a deprecated alias
  of `runner`.
- Test hierarchy (`test.h`, `src/test.cpp`), all deriving from the
  internal `detail::runnable_base` base (a `suite` stores its body in a
  `std::function<void (suite&)>`, since it runs later; a `test_case`,
  which runs within the `test()` call that creates it, refers to its
  body through the non-owning `detail::callable_ref`, so the body is
  never allocated). A test case can be created only on the suite whose
  body is running; the runner tracks it in `running_suite_`:
  - `top_suite` — the optional suite whose body is the code of `main()`,
    owned by each `runner` and added to the session by
    `runner::add_top_suite()`, which returns it; users do not construct
    it directly. Both `runner::initialise()` and `add_top_suite()` are
    optional; without the latter, only the suites added with
    `add_suite()` and the static suites run.
  - `suite` — a named group of test cases; `static_suite` is the
    statically-allocated variant.
  - `test_case` — a named sequence of checks inside a suite; test cases
    may be nested.
- `detail::reporter` (`reporter.h`) is the internal abstract base for
  formatting test results; the concrete implementations are
  `detail::reporter_human` (`reporter-human.h`, human-readable console
  output) and `detail::reporter_tap` (`reporter-tap.h`, TAP-format
  output for CI/tooling consumption). Custom reporters are not
  supported; the reporter is selected with the `--reporter` option or
  with `runner_options`.
  `check-result.h` (internal, `detail` namespace) holds the object
  returned by `expect()`/`require()` (`assume()` is a deprecated alias
  of `require()`): it stores the result, the source
  location, and the message accumulated via `operator<<`, and reports
  the outcome when it is destroyed, at the end of the expression
  statement.
- `expression-formatter.h`/`src/expression-formatter.cpp` and
  `reflection.h` provide the machinery behind the
  reports of the `expect()`/`require()` expressions, so failed checks
  print the actual operands and operator, not just "assertion failed".
- `function-comparators.h` supplies the function-based comparators used
  inside `expect (...)` expressions (the deprecated comparison operators
  are in `deprecated.h`); they return the expression templates of
  `detail.h`
  (`detail::compare_op` with the tags `equal_to`, `less`, ..., and the
  logical `and_op`, `or_op`, `not_op`), which the formatter reports.
  `extension.h` holds the concepts that constrain them, and `math.h`
  (`detail::math`) has the small `abs()` and `min_value()` helpers of
  the approximate comparisons. The
  application extensions reuse the same templates, through the
  `extension` namespace, so they need no formatter of their own.
- `deprecated.h` also holds the deprecated user-defined literals, type
  wrappers, and operators, each deprecated function individually.
- Headers declare, `inlines/*.h` hold template/inline bodies, `src/*.cpp`
  hold non-template definitions — keep new code split the same way when
  extending a header (declaration in `include/.../<name>.h`, inline
  bodies in `include/.../inlines/<name>-inlines.h`, non-inline definitions
  in `src/<name>.cpp`).
- Feature/behaviour macros (e.g. enabling reporters, exceptions support)
  are read from an optional, consumer-provided
  `micro-os-plus/micro-test-plus-defines.h` / `micro-os-plus/project-config.h`
  included at the top of `micro-test-plus.h`; do not assume a fixed
  configuration when reasoning about conditional compilation.

## Build System Integration

The library itself has no standalone build; it is consumed as source by
downstream projects via one of:

- **CMake** (`CMakeLists.txt`): defines `micro-os-plus::micro-test-plus`
  (INTERFACE), `micro-os-plus::micro-test-plus-objects-library` (OBJECT),
  and a STATIC library variant, all built from the same `src/*.cpp` list;
  they do not link `micro-os-plus::diag-trace`, which is an optional
  dependency of the package (see `xcdl-package.jsonc`).
- **meson** (`meson.build`): declares an equivalent
  `micro_os_plus_micro_test_plus_dependency`.
- **xPack/xCDL** (`xcdl-package.jsonc`): package metadata for the xpm
  package manager, and the source of the top-level `CMakeLists.txt` and
  `meson.build`, which are generated (they start with "DO NOT EDIT!") by
  `xpm run xcdl-export`. When adding, removing, or renaming a `.cpp`
  file, an include folder, or a dependency, change `xcdl-package.jsonc`
  and run the action again; do not edit the generated files (see the xcdl
  skill).

## Testing

Tests live in the `tests/` folder, which is its own npm/xpm project (own
`package.json`, `node_modules`) driven by `xpm` (the xPack project
manager) and GitHub Actions matrices. Sample test programs live under
`tests/sources/{empty,minimal,sample,suite,unit}/src`, each with its own
`CMakeLists.txt`, `meson.build` and `xcdl-library.jsonc`, and are built and
executed for each platform/toolchain combination — not run through a
single `ctest`/`meson test` command from the top level.

The `unit` program is a single executable that links the bodies of the
`unit-checks`, `unit-combinations`, `unit-exceptions`, and
`unit-miscellaneous` folders; `unit-common` holds their shared header,
and `unit-deprecated` and `unit-static-asserts` are separate programs.
The output of each program is compared with the reference files in
`tests/expected/{tap,txt}` (the `-noexcept` variants are for the builds
without exceptions, and the `-console`, `-console-quiet`, and `-colour`
variants hold the console output of the `unit` programs, captured on
the synthetic-posix platform): a change that alters the reports, or adds
or removes checks, must update them in the same commit (see "Tests" in
`.github/skills/project.md`).

The actions that complement those of `CLAUDE.md` (run from the
repository root):

```sh
xpm run test-latest -C tests        # native and qemu tests with latest compiler versions
xpm run test-all -C tests           # native and qemu tests with all compiler versions

xpm run test-synthetic-posix-cmake-clang -C tests    # native build with clang
xpm run test-qemu-cortex-m33-cmake-gcc -C tests      # cross build run under QEMU (Cortex-M33)
```

Other platforms available under `tests/platforms/` (each with its own
`test-<platform>-*` action): synthetic-posix (native),
qemu-cortex-{m0,m3,m33,m4,m7}, qemu-aarch32-a15, qemu-aarch64-a72,
qemu-riscv-{rv32imac,rv64imafdc}, nucleo-f411re{,-cubemx,-cubemx-startup},
nucleo-f767zi{,-cubemx}, nucleo-h533re{,-cubemx},
raspberry-pi-pico{,-sdk}, raspberry-pi-pico-2-{arm,riscv}{,-sdk}, and
raspberry-pi-zero-2-w-{aarch32,aarch64} (not yet functional).
`xpm run <action> -C tests` runs any action defined in
`tests/package.json`'s `xpack.actions` (inspect that file for the exact
generated action names, e.g.
`test-synthetic-posix-<builder>-gcc<version>`,
`test-qemu-cortex-<variant>-<builder>-gcc<version>`; with the version
omitted, the latest toolchain is used).

## Formatting

The formatter configurations are `maintenance/config/.clang-format` (C/C++),
`maintenance/config/.cmake-format.py` (CMake), and
`maintenance/config/.prettierrc.json` (JavaScript). The separator lines
around the blocks of includes and pragmas run up to column 79
(`// ---...---`).

## Doxygen Documentation

With every change of the code, in the same edit, write or update the
Doxygen comments of all the affected entities, including those in
`inlines/` and `src/`; never leave the documentation for a later step.
Apply the checks of `.github/skills/doxygen-review/SKILL.md` to every
edit, not only when asked for a documentation review.

## Platforms

- When asked to add or fix a board LED driver, follow the separate
  instructions in `.github/skills/led/SKILL.md`.
- When asked to add a standalone variant of a Nucleo board, follow
  `.github/skills/nucleo-standalone-platform/SKILL.md`.

## Footprint Benchmarks

When asked to measure the footprint of µTest++ or of the compared
frameworks, to upgrade the compared frameworks, or to update the
footprint figures of the website, follow the separate instructions in
`.github/skills/footprint-benchmarks/SKILL.md`.

## JavaScript Scripts

When asked to create a new `.mjs` (Node.js) script, follow the separate
instructions in `.github/skills/create-javascript-mjs/SKILL.md`; for the
conversion of an existing bash script, follow
`.github/skills/rewrite-bash-to-javascript/SKILL.md`.
