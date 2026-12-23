# There is no Outlook for Linux; evolution speaks EWS to Exchange Online.
# The option rather than the two packages: dbus activates the backend's
# daemons, and only evolutionWithPlugins' join lets them find the plugin.
{
  lib,
  config,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.mail {
    programs.evolution = {
      enable = true;
      plugins = [ pkgs.evolution-ews ];
    };
  };
}
