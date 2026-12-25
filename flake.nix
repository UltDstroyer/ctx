{
  description = "CTX and Solus desktop tools";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/cdaea047fcab9e534ffff5011e32872ec500665d";
    switcher.url = "github:UltDstroyer/ctx-switcher/bfed97e5bfd9a7e08727a21cf0094426cb7c2cf0";
    agent.url = "github:UltDstroyer/local-ai-agent/74619975c079a1b86073a7b3d037726f7f7a5322";
    voice.url = "github:UltDstroyer/voice-ai/56b12dac909df2c9e0e932f2817ff77e14aef4d8";
    solus.url = "github:UltDstroyer/solus/9f1fda3403056a74aa26a87cd6fb77a972b3b201";
    switcher.inputs.nixpkgs.follows = "nixpkgs";
    agent.inputs.nixpkgs.follows = "nixpkgs";
    voice.inputs.nixpkgs.follows = "nixpkgs";
    solus.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, switcher, agent, voice, solus }:
    let
      each = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
      bundle = system: profile: import ./nix/bundle.nix {
        pkgs = nixpkgs.legacyPackages.${system};
        parts = map (input: input.packages.${system}.default) [ switcher agent voice solus ];
        inherit profile;
      };
    in {
      packages = each (system: {
        default = bundle system null;
        inherit (solus.packages.${system}) solus-reference;
      });

      nixosModules.default = import ./nix/desktop.nix { inherit switcher solus bundle; };

      checks = each (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          evaluate = settings: (nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [ self.nixosModules.default {
              programs.solusCtx = settings;
              system.stateVersion = "24.11";
            } ];
          }).config;
          desktop = evaluate {
            enable = true;
            profile = { user = "student"; vault = "/home/student/My Notes"; };
          };
          services = desktop.systemd.user.services;
          package = desktop.programs.contextSwitcher.package;
        in {
          dispatch = pkgs.runCommand "check-ctx-dispatch" {} ''
            bash ${./nix/smoke.sh} ${self.packages.${system}.default}/bin
            touch "$out"
          '';
          desktop =
            assert !(evaluate {}).programs.contextSwitcher.enable;
            assert !((evaluate { enable = true; }).systemd.user.services ? solus-watch);
            assert services.solus-watch.unitConfig.ConditionUser == "student";
            assert services.solus-watch.serviceConfig.ExecStart == "${package}/bin/solus watch";
            assert services.context-switcher.serviceConfig.ExecStart == "${package}/bin/ctxd";
            assert !desktop.services.solus-evolution.enable;
            pkgs.runCommand "check-ctx-desktop" {} ''
              bash ${./nix/smoke.sh} ${package}/bin
              touch "$out"
            '';
        });
    };
}
