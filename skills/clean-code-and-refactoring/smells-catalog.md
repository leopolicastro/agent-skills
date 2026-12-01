# Code Smells Catalog

A reach-for-it list of smells, grouped by kind, with a recommended refactoring move.

Names in **bold** are the standard ones from Fowler's *Refactoring*, as catalogued at
[refactoring.guru](https://refactoring.guru/refactoring/smells). Cite a smell by that
name in a review finding or a commit message, so the reader has a concept and a fix to
look up, not an opinion to argue with. Smells without a bold name are ours.

This is the one catalog: `refactor` uses it to pick moves, and `multi-lens-review`'s
conventions reviewer uses it to name what it reports.

Several of these only mean something in class-based code — the inheritance and
interface section most of all. Skip the ones the language can't have rather than
stretching them to fit.

## Severity scale

- **🔴 Critical** — likely cause of bugs or perf issues; address before merging.
- **🟡 Worth fixing** — increases maintenance cost; address in next refactor pass.
- **🟢 Nuisance** — cosmetic / stylistic; fix when you're nearby.

Severity is a default, not a verdict. In a review, a smell earns a finding by what it
already costs in the diff in front of you, whatever its color here.

## Scope smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Large Class** — a god class (>200 LOC, >10 methods), gaining fields and methods in every feature | 🔴 | Multiple reasons to change; impossible to test in isolation | Extract classes by responsibility |
| **Long Method** (>20 LOC; Sandi rule: >5 LOC) — new lines keep landing in it | 🟡 | Doing many things; hard to name | Extract method per concept |
| **Long Parameter List** (>4 args) | 🟡 | Hard to call correctly; missing object | Introduce parameter object |
| **Primitive Obsession** (string for email everywhere) | 🟡 | Validation scattered; no place for behavior | Wrap in a value object |
| **Data Clumps** (3+ params travel together) | 🟡 | Same set of fields appears across signatures | Extract a class |
| **Feature Envy** (method uses another object's data more than its own) | 🟡 | Logic in the wrong place | Move method to the data's owner |
| **Data Class** — fields and accessors, no behavior, while callers do its work | 🟢 | The behavior that belongs to the data lives everywhere else | Move the callers' logic into it (Move Method) |
| **Inappropriate Intimacy** (two classes touching each other's internals) | 🟡 | Tight coupling; one change breaks both | Push boundary; expose proper messages |
| Cyclic dependency between modules | 🔴 | Can't test or change either independently | Introduce a third role; invert one direction |

## Change smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Divergent Change** — one class edited for several unrelated reasons | 🟡 | Every change risks the unrelated ones beside it | Extract a class per reason to change |
| **Shotgun Surgery** — one behavior change needs small edits across many files | 🟡 | Easy to miss one; suggests a missing module boundary | Move the scattered pieces into one place (Move Method, Move Field) |
| **Parallel Inheritance Hierarchies** — adding a class here forces one there | 🟡 | Adding a class requires adding two | Compose instead; extract role |

## Duplication smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Duplicate Code**, identical | 🟡 | Bug fixes need N edits | Extract function |
| **Duplicate Code**, similar but not identical | 🟢 then 🟡 | Wait for 3rd use; then Flock to abstraction | Apply Flocking Rules; introduce parameter or polymorphism |
| Duplicate copies that have drifted apart | 🔴 | A fix landed in one copy and not the other | Reconcile, then extract |
| Duplicate test setup | 🟢 | Tests fragile to setup changes | Extract helper or `setup` block; consider FactoryBot |

## Conditional smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Switch Statements** — `case` on type / `is_a?` / `kind_of?` | 🔴 | Open/Closed violation; new types require editing | Replace with polymorphism (one class per branch) |
| Switch statement returning different "kind" of result | 🟡 | Doing too many things | Extract per-case method or class |
| Long if/elsif chain on the same variable | 🟡 | Same as case on type | Hash dispatch or polymorphism |
| Flag argument (`fetch(force: true)`) | 🟡 | Function is two functions hiding | Split into two functions |
| Negative conditional that reads worse than positive | 🟢 | Cognitive load | Invert; rename predicate |
| Nested conditionals (>2 levels) | 🟡 | Hard to read; prone to bugs | Extract method; guard clauses |
| Conditional that replicates type check | 🔴 | Missing duck type | Introduce role / interface |

## Inheritance and interface smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Refused Bequest** — a subclass ignores most of what it inherits, or overrides it to raise or do nothing | 🟡 | The hierarchy lies about what's substitutable | Replace inheritance with delegation |
| **Alternative Classes with Different Interfaces** — two classes do one job under different method names | 🟡 | Callers can't swap them; the duck type is hiding | Rename to one interface; extract the shared role |
| **Temporary Field** — set in one code path, empty everywhere else | 🟡 | Readers can't tell when it's safe to use | Extract the path and its field into their own class |

## Dependency smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| Class instantiates its collaborators | 🟡 | Hard to test; rigid | Inject dependencies via initializer |
| Hardcoded class name in business logic | 🟡 | Future renames break unrelated code | Hide behind a method |
| Argument-order dependence | 🟡 | Caller has to remember positions | Use keyword arguments |
| Volatile-stable inversion (stable depends on volatile) | 🔴 | Stable code breaks on volatile change | Invert: introduce role; depend on role |
| **Message Chains** (`a.b.c.d`) | 🟡 | Demeter violation; many neighbors | Delegate or restructure |
| **Incomplete Library Class** — callers bolt workarounds onto a library you can't edit | 🟢 | The workaround gets copied to every caller | Wrap the library behind your own interface, and mock that, not the library |

## Naming smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| Magic numbers | 🟡 | Intent unclear | Named constants |
| Vague names (`data`, `info`, `manager`, `helper`) | 🟡 | Class doesn't have a real responsibility | Rename to its actual job; if you can't, the class is wrong |
| Misleading name (returns more than it says) | 🔴 | Bugs compound | Rename or split |
| Name doesn't match role (`Calculator` that also persists) | 🟡 | Single Responsibility violation | Split or rename |
| Pluralization mismatch | 🟢 | Reads wrong | Match singular/plural to cardinality |
| Inconsistent vocabulary (fetch/get/retrieve mixed) | 🟢 | Cognitive load | Pick one verb per concept |

## Comment smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Comments** — the comment explains *what* the code does | 🟡 | Better name would suffice | Extract method; better name |
| Comment is out of date | 🔴 | Misleads future readers | Delete or update |
| Commented-out code | 🟡 | Noise; git remembers | Delete |
| Section dividers in long file (`# ----- USERS -----`) | 🟡 | The file should be split | Extract files/classes |
| Mandatory javadoc-style on every method | 🟢 | Boilerplate; obscures intent | Document only public APIs |

## Dead weight smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| **Dead Code** — a variable, method, or class nothing references | 🟢 | Readers assume it matters; it rots unseen | Delete |
| Result computed and never used | 🟡 | Wasted work; readers assume it matters | Remove dead code |
| Same value fetched or computed twice in one path | 🟡 | Wasted work; the two copies can drift | Extract variable; reuse it |
| Unused import or dependency | 🟢 | Noise; slower loads and installs | Delete |
| Parameter gets the same value at every call site (tests included) | 🟢 | Callers pass what the function could own | Remove parameter |
| Variable that is only returned or passed straight on | 🟢 | One more name to track, for nothing | Inline variable — keep it if its name explains the expression |
| Hand-rolled version of a built-in | 🟢 | More code to read and to get wrong | Substitute algorithm — unless the built-in version is harder to read |
| **Middle Man** — a method, class, or wrapper that only forwards | 🟢 | Indirection that adds no meaning | Remove middle man; call the real one |
| **Lazy Class** — too little behavior to justify its own file | 🟢 | One more place to look, for nothing | Inline class; collapse hierarchy |
| **Speculative Generality** — a hook, parameter, or class built for a future that hasn't arrived | 🟡 | Maintained, tested, and read for a caller that doesn't exist | Inline or delete it; add it back when the second case arrives |

## Test smells

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| Test calls private methods directly | 🟡 | Brittle; test breaks on refactor | Test through public interface |
| Test setup is 30+ lines | 🔴 | SUT has too many dependencies | Refactor the SUT to take fewer collaborators |
| One test asserts on 5 things | 🟡 | When it fails, which one? | Split into multiple tests |
| Mocks of mocks of mocks | 🔴 | Testing mocks, not behavior | Use real objects or fewer collaborators |
| Tests share state | 🔴 | Order-dependent failures | Isolate; use `setup`/`teardown` |
| Slow tests (>1ms unit, >1s system) | 🟡 | Feedback loop suffers | Mock IO; profile setup |
| Eyeballing fixtures | 🟢 | Readability | Use FactoryBot / data builders |

## Performance smells (Rails-specific)

These are defects as much as smells: in a review they belong to the defects reviewer,
not the conventions one.

| Smell | Severity | Why it hurts | Move |
|---|---|---|---|
| N+1 query | 🔴 | Linear DB hits per record | `includes` / `preload` / `eager_load` |
| `.each` over a 100k row table | 🔴 | Memory blowup | `find_each(batch_size: 1000)` |
| `.count` on a relation that's already loaded | 🟡 | Extra `SELECT COUNT(*)` | Use `.size` or `.length` |
| Querying inside views | 🟡 | Logic in view; hard to optimize | Pull data in controller / presenter |
| Missing index on queried column | 🔴 | Sequential scan at scale | `add_index` migration |
| Fetching all columns via AR when 2 will do | 🟢 | Memory + bandwidth | `pluck` / `select` |
| Synchronous external API call in request path | 🔴 | User-blocking; can hang | Move to background job |

## Refactoring moves cheat sheet

For each smell, the typical mechanical refactor:

| Move | When |
|---|---|
| Extract Method | Long method; chunk has a name |
| Inline Method | Method body as clear as its name |
| Extract Variable | Same expression computed twice, or an expression that needs a name |
| Inline Variable | Variable's name adds nothing the expression doesn't say |
| Remove Dead Code | Code whose result is never used |
| Remove Parameter | Same argument at every call site |
| Substitute Algorithm | A built-in or simpler algorithm does the same job |
| Rename | Better name found |
| Move Method | Feature envy detected; data class whose callers do its work |
| Move Field | Shotgun surgery: the data lives far from what changes with it |
| Extract Class | Cohesive cluster of methods; divergent change; temporary field |
| Inline Class | Class no longer pulls weight |
| Collapse Hierarchy | Lazy subclass that barely differs from its parent |
| Hide Delegate | Demeter violation: caller traversing too deep |
| Remove Middle Man | Class is just forwarding; expose real one |
| Introduce Parameter Object | Long parameter list; parameters travel together |
| Replace Magic Number with Named Constant | Magic number in code |
| Replace Conditional with Polymorphism | Case on type / kind |
| Replace Type Code with Subclass | Type tag + behavior diverges by tag |
| Replace Inheritance with Delegation | Subclass uses only some superclass; refused bequest |
| Replace Delegation with Inheritance | Class is just forwarding all messages |
| Pull Up Method | Identical method in siblings |
| Push Down Method | Method only used by one subclass |
| Introduce Null Object | Many `if x.nil?` checks |
| Replace Error Code with Exception | Error returned via flag |
| Replace Exception with Test | Exception used for control flow |

## When NOT to refactor

- No tests cover the area. Add characterization tests first.
- Tight deadline + code is already shipped and working. Note debt; come back.
- Refactoring would cross a boundary you don't yet understand. Read first.
- You're designing for a feature that doesn't exist. Wait.
- The smell is a 🟢 nuisance and you're touching unrelated code.

## When to absolutely refactor

- A 🔴 smell will be touched as part of the change.
- The change is hard. ("Make the change easy, then make the easy change.")
- A bug pattern keeps recurring in the same area.
- You're onboarding a new developer and the code is the obstacle.
