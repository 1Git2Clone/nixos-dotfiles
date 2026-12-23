# The autoclicker scripts need ydotool's daemon.
{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    programs.ydotool.enable = true;
  };
}
