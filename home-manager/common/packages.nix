{pkgs, inputs, ...}:

{
  imports = [
  ];

  home.packages = with pkgs; [
    docker-compose
    nerd-fonts.jetbrains-mono
    tree
  ];
}
