{pkgs, inputs, ...}:

{
  imports = [
    inputs.nix-flatpak.homeManagerModules.nix-flatpak
  ];

  home.packages = with pkgs; [
    bluetui
    docker-compose
    libnotify
    nerd-fonts.jetbrains-mono
    tree
  ];
}
