# Notes on listing µTest++ in the Wikipedia list of unit testing frameworks

Date: 2026-11-18, on branch `xpack-development`.

Purpose: to record what was found when considering adding µTest++ to
<https://en.wikipedia.org/wiki/List_of_unit_testing_frameworks>, so that
the work can be resumed without repeating the research. Nothing has been
posted or edited on Wikipedia yet.

## Status

- The decision to add the entry is still open.
- The feature cells of the draft row below have not been filled in; the
  licence and the features must be read from the repository first.
- The Talk page edit request has not been drafted.

## Findings

Method: the rendered page and its Talk page were fetched, and the raw
wikitext of the page (`?action=raw`) was searched.

- The page describes its scope as "notable test automation frameworks
  commonly used for unit testing", and carries a maintenance banner
  (April 2018) about unverified or indiscriminate information in embedded
  lists. There is no explicit sourcing rule for the entries.
- A 2012 request for comments on the Talk page rejected the requirement
  that an entry must have its own Wikipedia article; the working standard
  is that an entry is verifiable. The thread has no recorded closure.
- One editor (2024) argued that frameworks without articles are likely not
  notable; this is a single opinion, not a consensus.
- The Talk page is lightly watched; the 2024 requests to add frameworks
  received no replies.
- The C++ table has the columns Name, License, xUnit, Fixtures, Group
  fixtures, Generators, Mocks, Exceptions, Macros, Templates, Grouping,
  Source, and Remarks. Comparable entries cite only their GitHub
  repository: Boost UT (listed as `μt`, citing `boost-experimental/ut`,
  dated March 2022) and snitch (access date 2023-10-16). doctest, Catch2,
  and CppUTest are also listed.

## Lessons

- The rendered-page fetch summarises the page with a small model, and it
  wrongly reported that Boost UT was not listed. The page uses the Greek
  letter μ (U+03BC), not the micro sign µ (U+00B5), and the name
  "Boost UT" does not appear. Always search the raw wikitext
  (`https://en.wikipedia.org/w/index.php?title=List_of_unit_testing_frameworks&action=raw`)
  with `grep -P` and both code points, instead of relying on the summary.
- The names `μTest` (a Scala library, listed in the Scala section) and
  `μt` (Boost UT) are already present, so the Remarks cell of a µTest++
  entry must be explicit, and the character convention must be decided
  on purpose (the existing entries use the Greek letter).

## Conflict of interest

The author of µTest++ should not add the entry directly, according to the
Wikipedia guideline on conflicts of interest. The recommended route is:

1. disclose the relationship on the user page and on the Talk page of the
   list;
2. post an edit request on the Talk page, with the table row and a
   citation of the project repository;
3. let an independent editor add the row or decline it.

## Draft row

The feature cells are deliberately left open. The values must be taken
from the repository, and each one verified, before posting.

```text
|-
| µTest++
| {{Free|[[MIT License|MIT]]}}
| ... Yes/No values for the ten feature columns ...
|<ref>{{cite web|url=https://github.com/micro-os-plus/micro-test-plus-xpack|title=micro-os-plus/micro-test-plus-xpack|website=GitHub.com|access-date=2026-11-18}}</ref>
| C++20 testing framework for embedded and general C++ projects, with no heap allocation for test cases, inspired by Boost UT.
```

The licence (`MIT`) is an assumption and must be confirmed in the
repository before posting.
