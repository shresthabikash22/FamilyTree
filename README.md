# Family Tree Program in Prolog

A logic programming project that models family relationships using Prolog facts,
derived rules, and recursive queries. The program covers four generations of a
sample family and supports queries for parent, sibling, grandparent, cousin,
ancestor, descendant, and more.

---

## Files

```
Assignment8/
├── familytree.pl   # Main Prolog source file
├── run.sh          # Shell script to run all queries automatically
├── querylist.txt   # Full list of sample queries with expected output
└── README.md       # This file
```

---

## Prerequisites

### SWI-Prolog

This program requires **SWI-Prolog** to be installed. No other libraries or
dependencies are needed.

#### Install on Ubuntu / Debian
```bash
sudo apt update
sudo apt install swi-prolog
```

#### Install on macOS (Homebrew)
```bash
brew install swi-prolog
```

#### Install on Windows
Download the installer from https://www.swi-prolog.org/download/stable
and follow the setup wizard.

#### Verify installation
```bash
swipl --version
```
You should see something like: `SWI-Prolog version 9.x.x`

---

## How to Run

### Option 1: Run all queries automatically (recommended)

Make the shell script executable, then run it:

```bash
chmod +x run.sh
./run.sh
```

This loads `familytree.pl`, executes `run_all/0` which runs every query
non-interactively, prints all results, and exits.

### Option 2: Run manually with Makefile

```bash
make run
```

If you do not have a Makefile, create one with:

```makefile
run:
	swipl -g "consult(familytree), run_all, halt" -t halt
```

### Option 3: Interactive REPL

Launch SWI-Prolog and load the file manually:

```bash
swipl
```

Then inside the REPL:

```prolog
?- [familytree].
true.

?- children_of(john, Kids).
Kids = [james, mary, sarah].

?- ancestors_of(lisa, A).
A = [elizabeth, john, mary, robert].
```

Press `;` after any result to see the next solution, or press `.` to stop.
Use `halt.` to exit the REPL.

---

## Sample Output

Running `./run.sh` produces the following output:

```
===== DIRECT RELATIONSHIPS =====
children_of(john) => [james, mary, sarah]
children_of(mary) => [lisa, tom]
parent(?, lisa) => mary

===== SIBLINGS =====
siblings_of(mary) => [james, sarah]
sibling(james, sarah) => true
brother(?, mary) => james
sister(?, james) => mary

===== GRANDPARENT =====
grandchildren_of(robert) => [james, mary, peter, sarah, susan]
grandchildren_of(john)   => [emma, lisa, lucas, mia, oliver, tom]
grandparent(john, emma)        => true
grandparent(elizabeth, emma)   => false  % elizabeth is great-grandparent (3 steps)

===== GREAT-GRANDPARENT =====
great_grandparent(robert, lisa) => true
great_grandparent(?, lisa)      => [elizabeth, robert]

===== ANCESTORS / DESCENDANTS =====
ancestors_of(mia)        => [elizabeth, john, robert, sarah]
ancestors_of(lisa)       => [elizabeth, john, mary, robert]
descendants_of(john)     => [emma, james, lisa, lucas, mary, mia, oliver, sarah, tom]
descendants_of(robert)   => [alice, emma, james, john, lisa, lucas, mary, mia, oliver, peter, sarah, susan, tom]
ancestor(robert, oliver) => true
ancestor(elizabeth, emma) => true

===== COUSINS =====
cousins_of(emma) => [lisa, lucas, mia, tom]
cousins_of(lisa) => [emma, lucas, mia, oliver]
cousin(lisa, tom)    => false  % lisa and tom are siblings, not cousins
cousin(emma, lucas)  => true

===== AUNT / UNCLE / NIECE / NEPHEW =====
aunt(?, lucas)      => [mary]
uncle(?, lisa)      => [james]
niece(susan, john)  => true
nephew(tom, james)  => true

===== COMMON ANCESTORS =====
common_ancestors_of(emma, lucas) => [elizabeth, john, robert]
common_ancestors_of(lisa, emma)  => [elizabeth, john, robert]

===== RELATED =====
related(mary, peter)  => true
related(robert, lisa) => true

===== SECOND COUSIN =====
second_cousin(X, Y) => false  % alice has no grandchildren in this tree

===== DONE =====
```

---

## Family Tree Structure

```
robert + elizabeth
├── john
│   ├── mary
│   │   ├── lisa
│   │   └── tom
│   ├── james
│   │   ├── emma
│   │   └── oliver
│   └── sarah
│       ├── lucas
│       └── mia
└── alice
    ├── peter
    └── susan
```

---

## Relationships Implemented

| Rule                  | Description                                      |
|-----------------------|--------------------------------------------------|
| `parent/2`            | Base fact — direct parent-child link             |
| `child/2`             | Inverse of parent                                |
| `grandparent/2`       | Two-step parent chain                            |
| `great_grandparent/2` | Three-step parent chain                          |
| `sibling/2`           | Share at least one common parent                 |
| `brother/2`           | Male sibling                                     |
| `sister/2`            | Female sibling                                   |
| `ancestor/2`          | Recursive — any number of generations up         |
| `descendant/2`        | Inverse of ancestor                              |
| `cousin/2`            | Parents are siblings                             |
| `second_cousin/2`     | Grandparents are siblings                        |
| `aunt/2`              | Female sibling of a parent                       |
| `uncle/2`             | Male sibling of a parent                         |
| `niece/2`             | Female child of a sibling                        |
| `nephew/2`            | Male child of a sibling                          |
| `related/2`           | Any ancestor, descendant, or shared-ancestor link|
| `common_ancestor/3`   | Finds a person who is ancestor of both X and Y   |

---

## Notes

- All list-returning predicates (`children_of`, `ancestors_of`, etc.) use
  `findall/3` + `sort/2` internally to eliminate duplicates and return a
  clean sorted list in one call.
- `grandparent(elizabeth, emma)` correctly returns `false` — elizabeth is
  emma's great-grandparent, not grandparent.
- `second_cousin/2` returns `false` because alice (the only sibling of john
  at the grandparent level) has no grandchildren in this tree.