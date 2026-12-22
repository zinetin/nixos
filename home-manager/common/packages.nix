{pkgs, inputs, ...}:

{
  imports = [
  ];

  home.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    tree
  ];
}
