# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

## Install

Kogworks runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first.

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

## Getting Started

A repository describes its factory in `.kogworks/factory.knv`:

```clojure
(use kogworks deffactory)

(deffactory my-project
  :roadmap "my-roadmap"
  :max-active 10
  :merge gh-direct
  :runner ringleader
  (roles (manager :agent "claude" :session "roadmap-manager")
         (worker :agent "claude")
         (reviewer :agent "claude")
         (design-reviewer :agent "claude-personal"
                          :brief ".kogworks/briefs/design-reviewer.md"
                          :max-rounds 3)))
```

Run `kogworks synth` to evaluate the factory and write the resolved settings to `.kogworks/factory.json`.

Run `kogworks controller` from the repository root to start the controller loop.

## Usage

```text
Run a software factory from a roadmap

Usage: kogworks [OPTIONS] <COMMAND>

Commands:
  controller     Run the factory loop for a repository
  synth          Write factory.json from factory.knv and print what changed
  check          Check factory.knv and factory.json
  apply          Set the roadmap's max active from the factory
  status         Print the roadmap's progress on one screen
  brief          Print the brief of a session
  help           Print the help of a command

Options:
  -h, --help     Print help
  -V, --version  Print version
```
