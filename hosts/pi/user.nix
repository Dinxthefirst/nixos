{...}: {
  config = {
    networking.hostName = "pi";
    environment.enableAllTerminfo = true;
    modules = {
      zsh.enable = true;
      family-tree.enable = true;
      pihole.enable = true;
    };
    systemd.services.family-tree.wantedBy = ["multi-user.target"];
  };
}
