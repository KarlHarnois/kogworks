# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

## Install

Kogworks runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first.

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

## Getting Started

Run `kog init --agent my-agent` in your repository, here the folder `my-project`, to get this `.kogworks/factory.knv`:

```clojure
(use kogworks deffactory)

(deffactory my-project
  :roadmap "my-project"
  :max-active 1
  :merge gh-direct
  :runner ringleader
  (roles (manager :agent "my-agent" :session "my-project-manager")
         (worker :agent "my-agent")
         (reviewer :agent "my-agent")
         (design-reviewer :agent "my-agent" :max-rounds 3)))
```

Run `kog synth` to evaluate the factory and write the resolved settings to `.kogworks/factory.json`.

Run `kog controller` from the repository root to start the controller loop.

## Usage

```text
Run a software factory from a roadmap

Usage: kog [OPTIONS] <COMMAND>

Commands:
  init           Set up .kogworks with a default factory and briefs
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
