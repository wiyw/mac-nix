{ user, ... }:
{
  nix-homebrew = {
    enable = true;
    enableRosetta = false;
    user = user;
    # Adopts the existing /opt/homebrew installation (keeps installed
    # packages, replaces Homebrew's own git repository).
    autoMigrate = true;
  };
}
