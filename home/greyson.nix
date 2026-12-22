{ user, ... }:
{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "26.11";

  imports = [
    ./zsh.nix
    ./git.nix
    ./packages.nix
    ./dotfiles.nix
    ./rice.nix
  ];
}
