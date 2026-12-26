{
  description = "kogworks: a factory file synthesizer for Knave repositories";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        knaveVersion = "0.24.0";

        knaveSource = pkgs.fetchCrate {
          pname = "knave";
          version = knaveVersion;
          hash = "sha256-rZ2Fd+MYK61vkatEKCCovsdUuZS8/ax0w4y0LxksQ8w=";
        };

        knave = pkgs.rustPlatform.buildRustPackage {
          pname = "knave";
          version = knaveVersion;
          src = knaveSource;
          cargoLock.lockFile = "${knaveSource}/Cargo.lock";
          doCheck = false;
        };

        knaveCommandantRevision = "3f0a85e3a7b5d3ab4d8953cffdfedb01555832bf";

        knaveCommandantSource = pkgs.fetchgit {
          url = "https://github.com/KarlHarnois/knave-commandant";
          rev = knaveCommandantRevision;
          hash = "sha256-2a+i8+SduUvjk5ilymMi9PrHu8xgVdiETDZp6pvMyHY=";
        };

        ledelintRevision = "67d735e0d9c632fc04508b53d4c42dcd1102e95b";

        ledelintSource = pkgs.fetchgit {
          url = "https://github.com/KarlHarnois/ledelint";
          rev = ledelintRevision;
          hash = "sha256-10RYPOSnMQE826i4NGTInQwSPQ+9rgxtIOBtu3GXOL4=";
        };

        vendoredCrates = pkgs.rustPlatform.importCargoLock {
          lockFile = ./Cargo.lock;
        };

        cliVersion =
          builtins.head (builtins.match ''.*:version "([^"]+)".*''
            (builtins.readFile ./src/cli.knv));

        versionSuffix =
          if self ? shortRev then "-g${self.shortRev}"
          else if self ? dirtyShortRev then "-g${self.dirtyShortRev}"
          else "";

        kogworks = pkgs.stdenv.mkDerivation {
          pname = "kogworks";
          version = "${cliVersion}${versionSuffix}";
          src = ./.;
          nativeBuildInputs = [ knave pkgs.cargo pkgs.rustc pkgs.rustfmt ];
          postPatch = ''
            substituteInPlace src/cli.knv \
              --replace-fail ':version "${cliVersion}"' ':version "${cliVersion}${versionSuffix}"'
          '';
          buildPhase = ''
            export HOME=$TMPDIR
            export CARGO_HOME=$TMPDIR/cargo
            mkdir -p $CARGO_HOME
            cat > $CARGO_HOME/config.toml <<CONFIG
            [source.crates-io]
            replace-with = "vendored"

            [source.vendored]
            directory = "${vendoredCrates}"

            [net]
            offline = true
            CONFIG
            export KOGWORKS_REV=${self.rev or ""}
            export XDG_CACHE_HOME=$TMPDIR/xdg-cache
            mkdir -p "$XDG_CACHE_HOME/knave/git"
            cp -r "${knaveCommandantSource}" "$XDG_CACHE_HOME/knave/git/${knaveCommandantRevision}"
            cp -r "${ledelintSource}" "$XDG_CACHE_HOME/knave/git/${ledelintRevision}"
            export CARGO_PROFILE_RELEASE_OVERFLOW_CHECKS=true
            knave build --release
          '';
          installPhase = ''
            install -Dm755 target/knave/kogworks/kogworks $out/bin/kog
          '';
          doInstallCheck = true;
          installCheckPhase = ''
            if ! grep --text --quiet "attempt to add with overflow" $out/bin/kog; then
              echo "kog was built without integer overflow checks"
              exit 1
            fi
          '';
          meta.mainProgram = "kog";
        };
      in
      {
        packages = {
          default = kogworks;
          inherit knave;
        };

        devShells.default = pkgs.mkShell {
          packages = [ knave pkgs.cargo pkgs.rustc pkgs.rustfmt pkgs.git ];
        };
      });
}
