# Kogworks

A deterministic controller that runs a software factory of agents from a roadmap ledger.

Kogworks synthesizes a factory file for a repository. Its controller advances the roadmap of that repository through rmap, a session runner and GitHub. The factory names its runner with `:runner`; `ringleader` is the only runner today, and a role's `:agent` is the runner's name for an agent.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/kogworks
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/kogworks/kogworks`.

The `controller` command runs `rmap`, `ringleader`, `gh` and `git` from the `PATH`, so install them first. Kogworks does not install them.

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
