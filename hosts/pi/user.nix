{...}: {
  config = {
    networking.hostName = "pi";
    environment.enableAllTerminfo = true;
    modules = {
      git.enable = true;
      zsh.enable = true;
      neovim.enable = true;
      tmux.enable = true;
      family-tree.enable = true;
    };
  };
}
