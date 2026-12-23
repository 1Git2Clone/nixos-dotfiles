{
  config,
  lib,
  pkgs,
  ...
}:
{
  home.packages =
    lib.optional config.term.roles.kitty pkgs.kitty
    ++ lib.optional config.term.roles.ghostty pkgs.ghostty;
}
