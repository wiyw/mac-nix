{ ... }:
{
  programs.git = {
    enable = true;
    lfs.enable = true;

    settings = {
      user = {
        name = "Greyson";
        email = "207949873+wiyw@users.noreply.github.com";
      };
      credential."https://github.com".helper = [ "" "!gh auth git-credential" ];
      credential."https://gist.github.com".helper = [ "" "!gh auth git-credential" ];
      safe.directory = "/Users/greyson/Projects/build";
    };
  };
}
