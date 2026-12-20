{
  modulesPath,
  lib,
  ...
}: {
  imports = [(modulesPath + "/installer/sd-card/sd-image-aarch64.nix")];

  nixpkgs.hostPlatform = "aarch64-linux";

  boot.supportedFilesystems.zfs = lib.mkForce false;

  fileSystems."/".options = ["noatime"];

  sdImage.compressImage = false;
  zramSwap = {
    enable = true; # 512MB RAM
    memoryPercent = 100; # use more of RAM as compressed swap
  };
  hardware.enableRedistributableFirmware = true; # WiFi firmware
  nix.settings.experimental-features = ["nix-command" "flakes"];

  networking = {
    nameservers = ["1.1.1.1" "9.9.9.9"];
    dhcpcd.extraConfig = "nohook resolv.conf";
    wireless = {
      enable = true;
      secretsFile = "/etc/wpa-secrets";
      networks."#Telia-CE535E".pskRaw = "ext:psk_home";
    };
  };

  services = {
    avahi = {
      enable = true;
      nssmdns4 = true;
      settings = {
        publish = {
          "disable-publishing" = false;
          publish-addresses = true;
        };
      };
    };
    openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        PermitRootLogin = "no";
      };
    };
    journald.settings.Journal = {
      SystemMaxUse = "50M";
      RuntimeMaxUse = "20M";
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

  # headless, trim fluff
  systemd.coredump.enable = false;
  documentation = {
    doc.enable = false;
    info.enable = false;
    nixos.enable = false;
  };
}
