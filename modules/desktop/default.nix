{
  pkgs,
  lib,
  config,
  ...
}:
with lib;
let
  cfg = config.modules.desktop;
in {
  options.modules.desktop.enable = mkEnableOption "desktop";

  config = mkIf cfg.enable {
    fonts.packages = with pkgs; [
      fira-code
      nerd-fonts.fira-code
      nerd-fonts.symbols-only
      noto-fonts
      font-awesome
    ];

    environment.systemPackages = with pkgs; [
      firefox
      pavucontrol
    ];

    services = {
      libinput = {
        enable = true;
        touchpad.middleEmulation = false;
      };
      xserver = {
        synaptics.enable = false;
        xkb = {
          layout = "dk";
          variant = "nodeadkeys";
        };
      };
    };

    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    xdg.portal = {
      enable = true;
      extraPortals = [pkgs.xdg-desktop-portal-gtk];
    };

    programs.mepo.locationBackends.geoclue = false;
  };
}
