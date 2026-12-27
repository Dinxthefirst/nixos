{...}: {
  config = {
    networking.hostName = "pi";
    environment.enableAllTerminfo = true;
    modules = {
      zsh.enable = true;
      pihole.enable = true;
    };
  };
}
