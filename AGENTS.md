# Kogworks

Kogworks is a Knave 0.22.0 project. Read `.agents/skills/writing-knave/SKILL.md` before you write Knave.

## Factory

The factory definition is `.kogworks/factory.knv`. It holds the line `(use kogworks deffactory)` and one `deffactory` form. The committed output is `.kogworks/factory.json`. `kogworks synth .kogworks` writes the output from the definition. NEVER edit `.kogworks/factory.json` by hand: the gate fails when the output differs from the definition.

`.kogworks/factory.knv` is outside `src/`. The line `(use kogworks deffactory)` imports `deffactory` from the `kogworks` library, which is this repository. `kogworks synth` and `kogworks check` fail when the line is missing.

## Gate

Run every command before you push. If a command fails, fix the cause and rerun the command, at most twice. If the command still fails, stop and ask the user.

**`knave test` needs `rmap` on the `PATH`.** If `rmap` is not on the `PATH`, the tests that run the real rmap fail. Only the generated `Knave` workflow skips those tests. The `factory` job of `.github/workflows/kogworks.yml` installs rmap from `KarlHarnois/rmap` `main` and runs them.

```sh
knave check
knave fmt --check
knave lint
knave build
knave task sync-readme-help
knave task ledelint
knave task check-file-lengths
./target/knave/kogworks/kogworks check .kogworks
knave test
```

`knave check`, `knave fmt` and `knave lint` do not reach `.kogworks` on their own. `kogworks check .kogworks` runs `knave check`, `knave lint` and `knave fmt --check` on `.kogworks/factory.knv`. `kogworks check .kogworks` then evaluates the factory and fails when the committed `.kogworks/factory.json` is stale. It changes no file in `.kogworks`.

`knave task check-file-lengths` fails when a `.knv` file under `src/` passes 150 lines, unless `tasks/file-lengths-baseline.txt` lists the file with a count it does not pass. NEVER add a file to the baseline or raise its count. When you split a listed file to 150 lines or fewer, delete its line from the baseline. When you delete or rename a listed file, delete its line from the baseline. When you shorten a listed file that still passes 150 lines, lower its count to the new line count.

**After `knave build`, `knave task sync-readme-help` rewrites the Usage section of `README.md` from `kogworks --help`.** If the task changes `README.md`, commit `README.md` with your change. NEVER edit the Usage section by hand: the `Kogworks` workflow fails when the section differs from the help output.

## Controller actions

**When you add a controller action, add one entry for the action to the `actions` table in `tests/controller-convergence-test.knv`.** The test stops the controller after each command of the action. It then checks that the next start converges.

## State

**rmap is the single source of truth for roadmap state.** Roadmap state is every record in this list:

- items
- reviews and their findings
- decisions and rulings
- deliveries to the manager

NEVER keep roadmap state in a repository file, a controller file or the memory of a session.

**If a change needs roadmap state that rmap cannot hold, stop before you build it.** Name the missing rmap feature. If your brief tells you to contact the manager, contact the manager. Otherwise, stop and ask the user. The user decides whether rmap gains the feature.
