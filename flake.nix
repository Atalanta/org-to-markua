{
  description = "Convert Org mode documents to Markua manuscripts for Leanpub";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-darwin" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system:
        f system nixpkgs.legacyPackages.${system});
    in {
      packages = forAllSystems (system: pkgs: {
        default = pkgs.writeShellApplication {
          name = "org-to-markua";
          runtimeInputs = [ pkgs.pandoc ];
          meta = {
            description = "Convert Org mode documents to Markua manuscripts for Leanpub";
            license = pkgs.lib.licenses.gpl3Plus;
            mainProgram = "org-to-markua";
          };
          text = ''
            usage="usage: org-to-markua INPUT.org [-o OUTPUT.md]"

            invalid() {
              echo "$usage" >&2
              exit 2
            }

            input=""
            output=""

            while [ $# -gt 0 ]; do
              case "$1" in
                -o) [ $# -ge 2 ] || invalid; output="$2"; shift 2 ;;
                -h|--help) echo "$usage"; exit 0 ;;
                -*) invalid ;;
                *) [ -z "$input" ] || invalid; input="$1"; shift ;;
              esac
            done

            [ -n "$input" ] || invalid

            args=(
              --from=${./src}/preserve-mathematical-blocks.lua
              --to=commonmark+footnotes
              --wrap=none
              --lua-filter=${./src}/preserve-mathematical-notation.lua
            )
            [ -z "$output" ] || args+=(-o "$output")

            # Footnote tags must be unique across the whole manuscript,
            # and pandoc numbers them from 1 in every file.
            name=$(basename "$input")
            args+=(--id-prefix="''${name%.*}-")

            pandoc "''${args[@]}" "$input"
          '';
        };
      });

      apps = forAllSystems (system: pkgs: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/org-to-markua";
          meta.description = self.packages.${system}.default.meta.description;
        };
      });

      checks = forAllSystems (system: pkgs: {
        unit = pkgs.runCommand "org-to-markua-unit" {
          nativeBuildInputs = [ pkgs.lua5_4 ];
        } ''
          lua ${./tests}/mathematical-notation-test.lua \
            ${./src}/mathematical-notation.lua

          lua ${./tests}/mathematical-blocks-test.lua \
            ${./src}/mathematical-blocks.lua

          lua ${./tests}/code-blocks-test.lua \
            ${./src}/code-blocks.lua

          touch $out
        '';

        fixtures = pkgs.runCommand "org-to-markua-fixtures" {
          nativeBuildInputs = [ self.packages.${system}.default ];
        } ''
          for expected in ${./tests/fixtures}/*.md; do
            name=$(basename "$expected" .md)

            org-to-markua "${./tests/fixtures}/$name.org" -o "$name.md"
            diff -u "$expected" "$name.md"
          done

          touch $out
        '';
      });

      devShells = forAllSystems (system: pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.pandoc pkgs.lua5_4 pkgs.gh ];
        };
      });
    };
}
