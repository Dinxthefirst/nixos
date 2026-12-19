{
  modulesPath,
  lib,
  ...
}: {
  imports = [(modulesPath + "/installer/sd-card/sd-image-aarch64.nix")];

  nixpkgs.hostPlatform = "aarch64-linux";
  networking.hostName = lib.mkForce "pi";

  boot.supportedFilesystems.zfs = lib.mkForce false;

  sdImage.compressImage = false;
  zramSwap.enable = true; # 512MB RAM
  hardware.enableRedistributableFirmware = true; # WiFi firmware
  nix.settings.experimental-features = ["nix-command" "flakes"];

  networking.wireless = {
    enable = true;
    secretsFile = "/etc/wpa-secrets";
    networks."#Telia-CE535E".pskRaw = "ext:psk_home";
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings = {
      publish = {
        "disable-publishing" = false;
        publish-addresses = true;
      };
    };
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  users.users.toft = {
    isNormalUser = true;
    extraGroups = ["wheel"];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOil0IxR3stJIXjbj1ZWyKJSpo/mp0IBOTm3MBi4tavR"
    ];
  };
  security.sudo.wheelNeedsPassword = false;
}
