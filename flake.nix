{
  description = "Algorithms sketchbook";

  inputs = {
    devenv = {
      inputs = {
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
        nixpkgs.follows = "nixpkgs";
      };
      url = "github:cachix/devenv";
    };

    devlib = {
      inputs = {
        devenv.follows = "devenv";
        flake-parts.follows = "flake-parts";
        git-hooks.follows = "git-hooks";
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
      };
      url = "github:shikanime-labs/devlib";
    };

    flake-parts = {
      inputs.nixpkgs-lib.follows = "nixpkgs";
      url = "github:hercules-ci/flake-parts";
    };

    git-hooks = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:cachix/git-hooks.nix";
    };

    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    treefmt-nix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:numtide/treefmt-nix";
    };
  };

  nixConfig = {
    extra-substituters = [
      "https://cachix.cachix.org"
      "https://devenv.cachix.org"
      "https://shikanime.cachix.org"
      "https://shikanime-studio.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cachix.cachix.org-1:eWNHQldwUO7G2VkjpnjDbWwy4KQ/HNxht7H4SSoMckM="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      "shikanime.cachix.org-1:OrpjVTH6RzYf2R97IqcTWdLRejF6+XbpFNNZJxKG8Ts="
      "shikanime-studio.cachix.org-1:KxV6aDFU81wzoR9u6pF1uq0dQbUuKbodOSP8/EJHXO0="
    ];
  };

  outputs =
    inputs@{
      devenv,
      devlib,
      flake-parts,
      git-hooks,
      treefmt-nix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        devenv.flakeModule
        devlib.flakeModule
        git-hooks.flakeModule
        treefmt-nix.flakeModule
      ];

      perSystem =
        {
          lib,
          pkgs,
          ...
        }:
        {
          checks = {
            algorithm-cc = pkgs.callPackage ./algorithm-cc/package.nix { };
            algorithm-elixir = pkgs.callPackage ./algorithm-elixir/package.nix { };
            algorithm-javascript = pkgs.callPackage ./algorithm-javascript/package.nix { };
            algorithm-ocaml = pkgs.callPackage ./algorithm-ocaml/package.nix { };
            algorithm-python = pkgs.callPackage ./algorithm-python/package.nix { };
          };

          # The hooks belong to the shells below; none is named "default", which
          # is the one this check reads.
          pre-commit.check.enable = false;

          devenv = {
            modules = [
              devlib.devenvModules.nix
              devlib.devenvModules.shell
              {
                treefmt.config.settings.formatter."dyff-json".excludes = [
                  "algorithm-javascript/package-lock.json"
                ];
                # treefmt --check walks gitignored generated artifacts (.devenv/,
                # .direnv/, .rumdl_cache/) and reformats them, failing devenv test.
                # devenv's treefmt integration renders `settings.global.excludes` to a
                # [global] table, which treefmt v2.5.0 only honours as a fallback when
                # the top-level `excludes` is empty. So we set the top-level
                # `settings.excludes` directly (the preferred key). gobwas/glob treats
                # `*' as crossing path separators, so `.devenv/*` already matches nested
                # files like `.devenv/state/files.json`.
                treefmt.config.settings.excludes = [
                  ".devenv/*"
                  ".direnv/*"
                  ".rumdl_cache/*"
                  ".pre-commit-config.yaml"
                  "node_modules/*"
                  "*.assetsignore"
                  "*.dockerignore"
                  "*.gcloudignore"
                  "*.gif"
                  "*.ico"
                  "*.jpg"
                  "*.png"
                  "*.svg"
                  "*.txt"
                  "*.webp"
                ];
              }
            ];
            shells = {
              algorithm-cc = {
                gitignore.templates = [
                  "tt:c"
                  "tt:c++"
                ];
                packages = [
                  pkgs.ninja
                  pkgs.gcc
                  pkgs.openssl
                  pkgs.binutils
                  pkgs.cmake
                  pkgs.gtest
                ];
                treefmt.config.programs = {
                  clang-format.enable = true;
                  cmake-format.enable = true;
                };
              };

              algorithm-elixir = {
                imports = [
                  devlib.devenvModules.elixir
                ];
              };
              algorithm-javascript = {
                imports = [
                  devlib.devenvModules.javascript
                ];
              };
              algorithm-ocaml = {
                imports = [
                  devlib.devenvModules.ocaml
                ];
              };
              algorithm-python = {
                imports = [
                  devlib.devenvModules.python
                ];
                languages.python.directory = "algorithm-python";
              };
            };
          };
        };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };
}
