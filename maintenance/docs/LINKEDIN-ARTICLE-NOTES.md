# Notes on the LinkedIn article about µTest++

Date: 2026-11-18, on branch `xpack-development`.

Purpose: to record how the LinkedIn article was planned and drafted, what
was corrected on the way, and the current draft, so that the work can be
resumed without repeating the research. Nothing has been posted.

## Status

- The goal is awareness; the audience is embedded and C++ developers.
- The draft below is complete, but not reviewed by the author.
- The chart exists (`footprint-m33.png`, copied to the Desktop of the
  author); it is not stored in the repository.
- The article was re-checked on 2026-12-01, against the repository at
  commit `96981d71`: no commit since the draft (2026-11-18) changed
  `website/`, `include/`, `src/`, or `tests/sources/`, so the figures, the
  platforms, and the descriptions are unchanged. The latest release is
  still `v6.0.1`.
- Open points are listed at the end.

## Decisions

- The article leads with a problem, not with the tool: most C++ test
  frameworks assume a desktop, and do not fit in the flash of a
  microcontroller.
- Boost UT is named prominently, since the function comparators were
  inspired by it, and it is the closest relative.
- The footprint figures are the **totals** (the size of the program), not
  the increase over the empty program, and they are those of the
  **Cortex-M33**, a platform that the article names. The baseline (80 KiB,
  from the full newlib and the µOS++ startup) is stated.
- The framing of the other frameworks is neutral (option B, chosen on
  2026-12-01, after the style rules of the outreach messages: avoid naming
  other projects negatively, avoid over-claiming). The title is a question
  ("What does a test framework cost in flash on a microcontroller?"), the
  text gives the range of the sizes and says that a typical 256 KiB part
  leaves room for only some of them, without "do not fit" or "wants over
  400". The chart is unchanged, with the 256 KiB line as a neutral
  reference, and the snitch note says that its figures depend on its
  configuration.
- On 2026-12-01 the author decided that the article does not mention µOS++
  yet (it is the subject of the outreach messages, and of the planned
  announcement of the super-project, not of this article).
- Boost.Test is dropped from the chart, with a note that it does not build
  without exceptions, which the AArch64 and RISC-V platforms require.
- The homepage of the website is not shown as an image: it adds little
  for a LinkedIn reader. If a second image is wanted, use the output of a
  failing check.

## Corrections made during the drafting

- "Lightweight, header-mostly" was rejected. The package builds `src/*.cpp`
  into a library, so it is not header-mostly. The description follows the
  website: a macro-free modern C++ testing framework with a small memory
  footprint, primarily intended for unit tests on embedded platforms.
  On 2026-12-01 the author confirmed that "lightweight" is acceptable: it
  is the agreed wording of the outreach messages, the LinkedIn profile, and
  the preview image ("a lightweight testing framework for embedded C++
  applications"), so the article uses it, without the header claim, and
  states the portability (the same test code on native builds, emulators,
  and physical boards, with multiple compiler versions) in the opening
  description. The statement in `CLAUDE.md` that
  the library is "header-mostly" should be corrected.
- The claim that the body of a test case is not heap-allocated was
  replaced by what the Embedded targets page documents: the test cases run
  on the stack of the caller, so the stack grows with the nesting depth.
- The "clang 17 minimum" was removed from the article, since it is not on
  the website.
- The first figures were the increases over the baseline; the author asked
  for the totals.
- The first chart source line contained a website URL that had been
  guessed; it was replaced by "µTest++ comparison page, measurements of
  2026-11-15".

## Sources of the facts

All figures are from the comparison page of the website
(`website/docs/getting-started/comparison/index.mdx`, measurements of
2026-11-15, µTest++ at commit `59947cf1`).

- Total flash on the Cortex-M33, in KiB: Catch2 573, snitch 557,
  GoogleTest 477, doctest 454, Boost UT 420, CppUTest 183, µTest++ 127,
  Unity 82; the empty program is 80.
- Total RAM on the Cortex-M33, in KiB: µTest++ 12, Boost UT 21, snitch 266.
- Toolchain: xPack GNU Arm GCC 15.2.1, `-Os`, full newlib.
- The rationale, the model of node-tap, and the Boost UT credit: the
  Overview, the Features and benefits, and the Rationale sections.
- Portable tests, QEMU, nine QEMU platforms, and the boards (Raspberry Pi
  Pico, Pico 2, STM32 Nucleo): the Intended use section of the User's Guide.
- Stack usage, builds without exceptions, and the cost of the template
  comparators: `website/docs/user/embedded-targets/index.mdx`.
- snitch: the default buffers take 255 KiB of RAM, and its test case needs
  more than the 8 KiB stack of the test platforms; on the Cortex-M33 the
  overflow stops the program.

## The chart

A horizontal bar chart of the total flash, sorted by size: all the
frameworks in the same neutral grey, µTest++ in orange, with a dark grey dashed line at 256 KiB and a dotted line at the 80 KiB baseline. It was
made with matplotlib (3.11.2) in a temporary virtual environment, with
this script:

```python
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

data = [
    ("Catch2", 573),
    ("snitch", 557),
    ("GoogleTest", 477),
    ("doctest", 454),
    ("Boost UT", 420),
    ("CppUTest", 183),
    ("µTest++", 127),
    ("Unity (C)", 82),
]
limit = 256
baseline = 80

names = [n for n, _ in data][::-1]
vals = [v for _, v in data][::-1]

grey = "#9aa5b1"
mine = "#e8590c"
colours = [mine if n == "µTest++" else grey for n in names]

fig, ax = plt.subplots(figsize=(10, 6.2), dpi=200)
bars = ax.barh(names, vals, color=colours, height=0.62)
ax.axvline(limit, color="#333333", linestyle="--", linewidth=1.8)
ax.axvline(baseline, color="#555", linestyle=":", linewidth=1.2)

ax.text(limit + 6, 7.62, "256 KiB flash", color="#333333", fontsize=11,
        fontweight="bold", va="bottom")
ax.text(baseline + 6, 7.62, "80 KiB: empty program", color="#555",
        fontsize=10, va="bottom", ha="left")

for b, v, n in zip(bars, vals, names):
    ax.text(v + 6, b.get_y() + b.get_height() / 2, f"{v}", va="center",
            fontsize=12, fontweight="bold" if n == "µTest++" else "normal")

ax.set_xlim(0, 650)
ax.set_ylim(-0.8, 8.1)
ax.set_xlabel("Total flash size, KiB (lower is better)", fontsize=11)
ax.set_title("Flash size of a minimal test program on a Cortex-M33",
             fontsize=15, fontweight="bold", loc="left", pad=28)
ax.text(0, 1.03, "One test case, two checks; GCC 15.2.1, -Os, newlib; "
        "includes the C library and startup code",
        transform=ax.transAxes, fontsize=9.5, color="#555")
for s in ("top", "right"):
    ax.spines[s].set_visible(False)
ax.tick_params(axis="y", labelsize=12)
fig.text(0.01, 0.01, "Source: µTest++ comparison page, measurements of 2026-11-15",
         fontsize=8, color="#777")
fig.tight_layout(rect=(0, 0.02, 1, 1))
fig.savefig("footprint-m33.png")
```

The label "empty program: 80 KiB" sits slightly past the left axis; this is
cosmetic. If the figures on the website change (for example, after the
footprint benchmarks are re-run), update the `data` list, the baseline,
and the date of the source line.

## The article

**Image 1: the chart (`footprint-m33.png`)**

### What does a test framework cost in flash on a microcontroller?

Most C++ test frameworks were designed with desktop machines in mind. On a
microcontroller, the flash size decides what you can run.

I wanted to know how much a test framework takes, so I measured it. I wrote
the smallest useful test program, with one test case and two checks, and
built it with µTest++ and seven other frameworks for a Cortex-M33. The
chart shows the total flash size of each program, including the C library
and the startup code. An empty program on the same setup is 80 KiB.

The totals range from 82 to 573 KiB. Unity, which is written in C and has
no generic comparisons, is the smallest, at 82 KiB. Among the C++
frameworks, µTest++ needs 127 KiB and CppUTest 183 KiB, while Catch2,
snitch, GoogleTest, doctest and Boost UT need between 420 and 573 KiB. A
typical 256 KiB part, marked on the chart, leaves room for only some of
them.

#### Why another framework

The established frameworks are built for broad use, with many features. For
embedded unit tests, I wanted something simpler, with a small footprint.

µTest++ is a lightweight, macro-free C++20 testing framework for embedded
applications. It is designed to be portable: a
project can run the same test code on native builds, on emulators and on
physical boards, and with multiple compiler versions. Its model, with
suites, nested test cases and TAP results, follows node-tap, and its
function comparators were inspired by Boost UT, which I am glad to credit.
It is intended for unit tests: the functions, classes and modules of a
project, tested through their interfaces, in isolation from the hardware.

#### What a test looks like

```cpp
ts.test ("Number", [] (auto& t)
  {
    t.expect (mt::eq (answer (), 43)) << "answer is 43";
  });
```

When the check fails, the report gives the file and line, and the actual
operands:

```text
• Number
    ✗ answer is 43 FAILED (mtp.cpp:12, 42 == 43)
```

There are no macros. The check is an ordinary function call that captures
its source location, so scope, types and overloads work as in any other C++
code, and a custom type can have its own comparator, reported in the same
way.

#### Where the size comes from

Boost UT already reports the operands of a failed check through function
comparators. µTest++ keeps the idea and does not use the C++ stream
library, which is the main reason for the difference: 127 KiB against
420 KiB on the same target. The static RAM follows the same pattern, at
12 KiB in total against 21 KiB for Boost UT.

#### Write once, run natively and on the target

The tests are best written as portable programs, so the same sources build
for the development machine and for the target, with each of the compiler
versions that the project supports. Native runs are fast, and
allow a debugger and the sanitisers. Runs on the target reveal what only
the target shows: the sizes of the types, the cross toolchain and its C
library, builds without exceptions, and the limits of the stack and the
memory.

For the target, QEMU is the recommended platform. It emulates Cortex-M,
Cortex-A and RISC-V cores, needs no hardware, and runs unattended in CI.
The project tests itself on nine QEMU platforms and on physical boards
(Raspberry Pi Pico and Pico 2, and STM32 Nucleo).

Other points that matter on embedded targets:

- It builds without exceptions, where a failed requirement aborts the run.
- Results are in TAP format by default, for CI tooling, and human-readable
  on request.
- Suites register themselves through static constructors.
- It integrates with CMake, meson and the xpm package manager.

#### What to know before you adopt it

- It needs C++20.
- It has no mocking, no fixture classes and no leak detection, and you
  cannot write your own reporters.
- Test cases run on the stack of the caller, so the stack needed grows with
  the nesting depth. On a typical 8 KiB test stack, deep nesting must be
  planned.
- The comparators are templates, so each distinct pair of operand types
  adds to the program size.
- The community is small compared with GoogleTest or Catch2.
- If you write C and need the smallest possible footprint, Unity is still
  the answer.

#### Notes on the measurement

- The programs were built with the xPack GNU Arm toolchain, GCC 15.2.1, at
  `-Os`, with full newlib.
- snitch is measured with its default capacities; its static buffers can
  be reduced with its configuration options, and the figures shrink
  accordingly. With the defaults, its test case needs more stack than the
  8 KiB of my test platform, which the Cortex-M33 detects and stops.
- Boost.Test is not in the chart, because it does not build without
  exceptions, which my AArch64 and RISC-V platforms require.
- The figures are for one test case with two checks. The cost of further
  checks and the run time were not measured.
- The programs, toolchains and versions are in the repository.

#### Try it

µTest++ is open source under the MIT licence. Try it on your own target,
and if it does not build, or your numbers differ, I would like to hear
about it.

- Website: <https://micro-os-plus.github.io/micro-test-plus-xpack/>
- GitHub: <https://github.com/micro-os-plus/micro-test-plus-xpack>

Hashtags: `#embedded` `#cpp` `#unittesting` `#cortexm` `#riscv`

## The short version

A post of the same content, to be used with the chart as the only image, or
as the teaser of the article. It follows the same decisions as the article
(neutral framing, "lightweight", the portability in the description, no
mention of µOS++).

**Image: the chart (`footprint-m33.png`)**

What does a test framework cost in flash on a microcontroller?

I measured the smallest useful test program, with one test case and two
checks, built with eight frameworks for a Cortex-M33. The chart shows the
total flash size of each program, including the C library and the startup
code. An empty program on the same setup is 80 KiB.

The totals range from 82 to 573 KiB. Unity, written in C, is the smallest.
Among the C++ frameworks, µTest++ needs 127 KiB and CppUTest 183 KiB, while
Catch2, snitch, GoogleTest, doctest and Boost UT need between 420 and
573 KiB. A typical 256 KiB part leaves room for only some of them.

µTest++ is a lightweight, macro-free C++20 testing framework for embedded
applications. It is designed to be portable: the same test code runs on
native builds, on emulators and on physical boards, and with multiple
compiler versions. Its function comparators were inspired by Boost UT, and
it does not use the C++ stream library, which is the main reason for the
difference in size.

A failed check reports the actual operands:

```text
✗ answer is 43 FAILED (mtp.cpp:12, 42 == 43)
```

Before adopting it, note that it needs C++20, has no mocking, fixture
classes or leak detection, does not support custom reporters, and runs the
test cases on the stack of the caller, so deep nesting needs planning on
small stacks.

The programs were built with GCC 15.2.1, at `-Os`, with full newlib. snitch
is measured with its default capacities, which its configuration can
reduce. Boost.Test is not included, because it does not build without
exceptions, which my AArch64 and RISC-V platforms require. The programs and
the versions are in the repository.

Try it on your own target; if it does not build, or your numbers differ, I
would like to hear about it.

- Website: <https://micro-os-plus.github.io/micro-test-plus-xpack/>
- GitHub: <https://github.com/micro-os-plus/micro-test-plus-xpack>

Hashtags: `#embedded` `#cpp` `#unittesting` `#cortexm` `#riscv`

## Open points

1. The article is about 900 words (counted with `wc -w`, including the
   code blocks); the short version is about 320 words,
   and can also be used as the teaser post that links to the article. The
   short version drops the code of the test, the list of the embedded
   features, and the detail of the stack and of the template comparators.
2. The first three lines are all that LinkedIn shows before "see more":
   the title and the first paragraph carry the hook.
3. The tone has no contractions, to match the project style; LinkedIn
   readers often prefer a more personal voice.
4. The chart and the text compare against 256 KiB, an illustrative size,
   not a measured limit. The Intended use page recommends Nucleo boards with at
   least 256 KiB of flash, preferably 512 KiB, and says that a minimal
   test program takes over 120 KiB with the full newlib; a reader may
   notice that 127 KiB is a large share of 256 KiB, which is why the
   baseline is stated.
5. The snitch row of the chart has no footnote in the image; the text
   covers it.
6. The sentence "the programs, toolchains and versions are in the
   repository" should be checked against the benchmark folder
   (`tests/sources/benchmarks`), which should hold a short instruction
   for reproducing the figures.
7. Done: the "header-mostly" description in `CLAUDE.md` was corrected
   (commit `21fedf39`).
8. Nothing has been posted; the posting date, and whether to post the
   article as a LinkedIn Article or as a teaser, are open.
