{ switcher, solus, bundle }:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.solusCtx;
  profile = cfg.profile;
  package = bundle pkgs.stdenv.hostPlatform.system profile;
in {
  imports = [ switcher.nixosModules.default solus.nixosModules.solus-evolution ];
  options.programs.solusCtx = {
    enable = lib.mkEnableOption "CTX with local Solus tools";
    profile = lib.mkOption {
      default = null;
      description = "Optional login and initialized vault for automatic indexing.";
      type = lib.types.nullOr (lib.types.submodule {
        options = {
          user = lib.mkOption { type = lib.types.strMatching "[a-z_][a-z0-9_-]*"; };
          vault = lib.mkOption { type = lib.types.strMatching "/.+"; };
          stateFolder = lib.mkOption {
            type = lib.types.strMatching "[A-Za-z0-9][A-Za-z0-9._-]{0,159}";
            default = "Solus";
          };
        };
      });
    };
  };

  config = lib.mkIf cfg.enable {
    programs.contextSwitcher = { enable = true; inherit package; };
    systemd.user.services.solus-watch = lib.mkIf (profile != null) {
      description = "Refresh the configured Solus index";
      wantedBy = [ "default.target" ];
      unitConfig.ConditionUser = profile.user;
      environment = {
        SOLUS_VAULT = profile.vault;
        SOLUS_STATE_FOLDER = profile.stateFolder;
      };
      serviceConfig = {
        ExecCondition = toString (pkgs.writeShellScript "solus-configured" ''
          test -f "$SOLUS_VAULT/$SOLUS_STATE_FOLDER/config.json"
        '');
        ExecStart = "${package}/bin/solus watch";
        Restart = "on-failure";
        RestartSec = "30s";
      };
    };
  };
}
