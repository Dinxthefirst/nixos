{
  lib,
  config,
  ...
}:
with lib;
let
  cfg = config.modules.pihole;
in {
  options.modules.pihole.enable = mkEnableOption "pihole";

  config = mkIf cfg.enable {
    services.pihole-ftl = {
      enable = true;
      settings = {
        # External DNS Servers quad9 and cloudflare
        dns.upstreams = ["1.1.1.1" "9.9.9.9"];
      };
      lists = [
        {
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/pro-onlydomains.txt";
          type = "block";
          enabled = true;
          description = "hagezi blocklist";
        }
      ];
    };

    services.pihole-web = {
      enable = true;
      ports = ["8080"];
    };

    networking.firewall = {
      allowedTCPPorts = [53 8080];
      allowedUDPPorts = [53];
    };
  };
}
