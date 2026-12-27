# Kogworks

Kogworks is a Knave 0.24.0 project. Read `.agents/skills/writing-knave/SKILL.md` before you write Knave.

## Factory

The factory definition is `.kogworks/factory.knv`. It holds the line `(use kogworks deffactory)` and one `deffactory` form. The committed output is `.kogworks/factory.json`. `kog synth .kogworks` writes the output from the definition. NEVER edit `.kogworks/factory.json` by hand: the gate fails when the output differs from the definition.

`.kogworks/factory.knv` is outside `src/`. The line `(use kogworks deffactory)` imports `deffactory` from the `kogworks` library, which is this repository. `kog synth` and `kog check` fail when the line is missing.

## Gate

Run every command before you push. If a command fails, fix the cause and rerun the command, at most twice. If the command still fails, stop and ask the user.

**Run every `knave` command and every `kog` command from the root of your checkout through `nix develop -c`.** The flake of the checkout puts the Knave version of `project.knv` first on the `PATH`. The installed `knave` MAY have another version. NEVER update the installed `knave` for the gate.

**`knave test` needs the `rmap` of `KarlHarnois/rmap` `main` first on the `PATH`.** The gate takes that `rmap` from the flake of `KarlHarnois/rmap`, because the installed `rmap` MAY be older. Without a current `rmap`, the tests that run the real rmap fail. Only the generated `Knave` workflow skips those tests. The `factory` job of `.github/workflows/kogworks.yml` builds the same `rmap` and runs them.

```sh
nix develop -c knave check
nix develop -c knave fmt --check
nix develop -c knave lint
nix develop -c knave build
nix develop -c knave task sync-readme-help
nix develop -c knave task ledelint
nix develop -c knave task check-file-lengths
nix develop -c knave task check-folder-sizes
nix develop -c knave task check-imports
nix develop -c knave task check-parameter-counts
nix develop -c ./target/knave/kogworks/kogworks check .kogworks
nix develop -c nix shell --refresh github:KarlHarnois/rmap -c knave test
```

`knave check`, `knave fmt` and `knave lint` do not reach `.kogworks` on their own. `kog check .kogworks` runs `knave check`, `knave lint` and `knave fmt --check` on `.kogworks/factory.knv`. `kog check .kogworks` then evaluates the factory and fails when the committed `.kogworks/factory.json` is stale. It changes no file in `.kogworks`.

`knave task check-file-lengths` fails when a `.knv` file under `src/` passes 150 lines, unless `tasks/file-lengths-baseline.txt` lists the file with a count it does not pass. NEVER add a file to the baseline or raise its count. When you split a listed file to 150 lines or fewer, delete its line from the baseline. When you delete or rename a listed file, delete its line from the baseline. When you shorten a listed file that still passes 150 lines, lower its count to the new line count.

**`knave task check-folder-sizes` fails when a folder holds more than 15 `.knv` files directly.** When a folder would pass 15 files, split it into subfolders by concept. NEVER add a folder to `tasks/folder-size-exceptions.txt` without the owner's decision.

**`knave task check-parameter-counts` fails when a function in `src/` takes more than four parameters.** When a function would take a fifth parameter, group the values that belong together into a struct named after what they mean, or split the function. NEVER add a function to `tasks/parameter-count-exceptions.txt` without the owner's decision.

**A file that reaches 150 lines has more than one responsibility or leaks its internal details to its callers, so treat it as a design problem, not a space problem.** Step back, then extract each responsibility that does not belong into its own module, or hide the leaked details behind its interface.

**After `knave build`, `knave task sync-readme-help` rewrites the Usage section of `README.md` from `kog --help`.** If the task changes `README.md`, commit `README.md` with your change. NEVER edit the Usage section by hand: the `Kogworks` workflow fails when the section differs from the help output.

**`README.md` holds only a one-line description, the install steps, a short getting-started example and the Usage section.** NEVER describe a feature, a controller rule or a log line in `README.md`. Tests and item criteria describe behavior. The help of a command says only what the command does and when to run it.

## Architecture

**Follow these rules in every module under `src/`.** The `writing-knave` skill holds the other design rules.

- A module has one responsibility.
- A module exports only the names that callers outside the module use.
- A module imports as few modules as it can.
- Pure modules hold the decisions.
- Keep commands, files and the clock at the edges, behind the existing ports.
- A pure module NEVER imports a module with effects.
- NEVER store a struct field that other fields of the struct can compute.
- Test a pure module without fakes.
- NEVER name a module after a technical role, such as `utils`, `types` or `helpers`.
- Split a module where its concepts split. NEVER name a module with a part number or a leftover name, such as `-2`, `-rest` or `-misc`.
- When two modules share a type, move the type into a module that both import. NEVER import in a cycle.

**A module with effects is a module that does any of these, directly or through a function it calls.** Every other module is pure.

- runs a command
- reads or writes a file
- reads the clock

**`knave task check-imports` fails on an import cycle.** The task also fails when a module outside `src/controller` other than `main` imports a module under `src/controller`. If another module needs a module under `src/controller`, move the needed module out of `src/controller`.

**`nix develop -c knave task check-imports` enforces the rule that a pure module NEVER imports a module with effects.** The task derives the modules with effects from the code under `src/` and names both modules of each forbidden import. The task also counts a module that sleeps as a module with effects. The task allows the import in these places:

- `main`
- a port builder, such as `local-clock`
- a function that `main` or a port builder holds in a port, and each function that the held function calls

**A port builder is a function that `main` calls and whose whole body is the constructor call of a port.** Only `main` MAY call a port builder.

If the task reports an import, take the function through a port instead.

## Controller actions

**When you add a controller action, add one entry for the action to the `actions` table in `tests/e2e/controller/convergence-tests.knv`.** The test stops the controller before the first command that changes state. It also stops the controller after each command that changes state. After each stop, it checks that the next start converges.

**If an action runs a new command that only reads, add the command to the reads of its fake in `tests/fixtures/convergence/bin/`.** The fakes count every other command as a change of state.

## Tests

**Put the unit tests of `src/<path>/<name>.knv` in `tests/unit/<path>/<name>-tests.knv`.** A unit test checks the behavior of its file's module and MAY import other modules to build its input. Put a test that runs the built program in `tests/e2e/`. Put a check of the repository in `tests/repo/`. Put captured test data in `tests/fixtures/`, and code that several tests share in `tests/support/`.

**A test factory is a function in `tests/support/factories/` that returns one record or one rmap JSON document with default values.**

**Build a record or an rmap JSON document in a test only through its test factory.** Change a field with `assoc` on the factory's result. The test factories cover two kinds of value:

- every record that tests build in two or more files
- every rmap JSON document that a test writes by hand and feeds to the fake rmap or to a parser

**If a test builds a record in a second file and the record has no test factory, add one.**

**If rmap output gains a field or a record gains a field, add the field to its test factory.** NEVER add the field to each test.

**Set every value that a test asserts on, even when the factory default holds that value.**

**If a test feeds a malformed or partial rmap document to a parser, the test MAY hold that text inline.**

**Keep captured rmap output in `tests/fixtures/rmap/` as a snapshot file.** Capture each snapshot from a scratch ledger. NEVER capture a snapshot from the ledger of this repository.

## State

**rmap is the single source of truth for roadmap state.** Roadmap state is every record in this list:

- items
- reviews and their findings
- decisions and rulings
- deliveries to the manager

NEVER keep roadmap state in a repository file, a controller file or the memory of a session.

**NEVER write a file that keeps a copy of derivable data, such as a rendered brief or a cache.** Derive the data from the repository and rmap each time a command needs it.

**If a change needs roadmap state that rmap cannot hold, stop before you build it.** Name the missing rmap feature. If your brief tells you to contact the manager, contact the manager. Otherwise, stop and ask the user. The user decides whether rmap gains the feature.
