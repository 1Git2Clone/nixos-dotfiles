{
  lib,
  config,
  ...
}:
{
  config = lib.mkIf config.dotfiles.roles.podman {
    virtualisation.podman.enable = true;
  };
}
