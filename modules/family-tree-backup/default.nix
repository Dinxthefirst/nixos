{
  pkgs,
  lib,
  config,
  specialArgs,
  ...
}:
with lib;
let
  cfg = config.modules.family-tree-backup;
  user = specialArgs.user;
in {
  options.modules.family-tree-backup = {
    enable = mkEnableOption "family-tree-backup";
    host = mkOption {
      type = types.str;
      default = "pi";
      description = "SSH host running family-tree";
    };
    dest = mkOption {
      type = types.str;
      default = "/home/${user}/ft-backups";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.family-tree-pull = {
      description = "Pull family tree data from ${cfg.host}";
      path = [pkgs.rsync pkgs.openssh];
      serviceConfig = {
        Type = "oneshot";
        User = user;
      };
      script = ''
        mkdir -p ${cfg.dest}
        rsync -a --rsync-path="sudo rsync" \
          ${user}@${cfg.host}:/var/lib/family-tree/ ${cfg.dest}/
      '';
    };

    systemd.timers.family-tree-pull = {
      wantedBy = ["timers.target"];
      timerConfig = {
        OnCalendar = "weekly";
        Persistent = true; # runs at next boot if PC was off
      };
    };
  };
}
