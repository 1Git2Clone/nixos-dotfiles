# mpris-proxy (autostart.lua) ships with bluez.
{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    hardware.bluetooth.enable = true;
    services.blueman.enable = true;
  };
}
