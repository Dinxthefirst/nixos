{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    vim
    nurl
    fastfetch
    alejandra
    ncdu
    zip
    unzip
  ];
}
