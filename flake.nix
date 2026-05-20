{
  description = "Infrastructure-focused Nix flake for em-aws-infra";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = f:
        lib.genAttrs systems (system:
          f (import nixpkgs {
            inherit system;
          }));
    in {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [
            ansible
            ansible-lint
            awscli2
            bashInteractive
            coreutils
            curl
            git
            gnugrep
            graphviz
            gnumake
            inframap
            jq
            opentofu
            python3
            tflint
            yq-go
          ];

          shellHook = ''
            export TF_IN_AUTOMATION=1
            alias terraform=tofu
            echo "em-aws-infra dev shell ready: tofu, aws, ansible, inframap, graphviz"
          '';
        };
      });
    };
}