# wireplumber ships wpctl, which the XF86Audio* keybinds call.
{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.desktop {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
    };
  };
}
