{
  pkgs,
  config,
  ...
}: {
  config = {
    networking.hostName = "laptop";
    environment.systemPackages = with pkgs; [
      brightnessctl
    ];
    modules = {
      desktop.enable = true;
      zen.enable = true;
      latex.enable = false;
      hyprland.enable = true;
      gnome.enable = false;
      network.enable = true;
      git.enable = true;
      zsh.enable = true;
      vscode.enable = true;
      direnv.enable = true;
      obsidian.enable = true;
      docker.enable = false;
      flatpak.enable = false;
      neovim.enable = true;
      tmux.enable = true;
      bluetooth.enable = true;
      alacritty.enable = false;
      ghostty.enable = true;
      typst.enable = true;
      zoxide.enable = true;
    };
  };
}
