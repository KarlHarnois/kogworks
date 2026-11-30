# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

Kogworks synthesizes a factory file for a repository, then its controller advances the roadmap through rmap and ringleader.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/kogworks/kogworks`.

The `controller` command runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first. Kogworks does not install them.

## Factory

A repository describes its factory in `.kogworks/factory.knv`. Each clause of the `roles` form names a role and its agent, and may name a skill and a brief:

```clojure
(roles (worker :agent "opencode"
               :skill "writing-knave")
       (reviewer :agent "opencode"
                 :brief "docs/reviewer-brief.md"))
```

A role without `:brief` gets the brief `.kogworks/briefs/<role name>.md`, so the `worker` role above gets `.kogworks/briefs/worker.md`.

## Usage

```text
Run a software factory from a roadmap

Usage: kogworks [OPTIONS] <COMMAND>

Commands:
  controller  Run the factory loop for a repository
  synth       Write factory.json from factory.knv
  check       Check factory.knv and factory.json
  apply       Set the roadmap's max active from the factory
  help        Print the help of a command

Options:
  -h, --help  Print help
```
