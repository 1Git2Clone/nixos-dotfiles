# Every machine, as the roles it turns on. `system` names modules/'s roles
# (nixos-rebuild); `home` names dotfiles-term's, dotfiles-desktop's and
# home/'s (nix run .#switch). Hardware, disks and one-machine details stay in
# hosts/<name>/default.nix, and hosts/<name>/home.nix when the home has any.
let
  terminal = [
    "base"
    "identity"
    "agents"
    "secrets"
    "kitty"
    "ghostty"
  ];
  desktop = terminal ++ [
    "hyprland"
    "apps"
    "assets"
    "browsers"
  ];
in
{
  # Lenovo IdeaPad 1 15AMN7.
  hutao-laptop = {
    system = [
      "base"
      "machine"
      "network"
      "syncthing"
      "desktop"
      "gaming"
      "flatpak"
      "peripherals"
      "mail"
    ];
    home = desktop ++ [
      "peripherals"
      "wallpaper-engine"
      "flatpak"
    ];
  };

  # Ryzen 5 3600X, RX 5600 XT.
  hutao-desktop = {
    system = [
      "base"
      "machine"
      "network"
      "syncthing"
      "desktop"
      "gaming"
      "flatpak"
      "peripherals"
      "printing"
      "sunshine"
      "podman"
      "mail"
    ];
    home = desktop ++ [
      "peripherals"
      "flatpak"
    ];
  };

  # The desktop under QEMU, no install.  nix run .#vm
  hutao-vm = {
    system = [
      "base"
      "desktop"
    ];
    home = [
      "base"
      "kitty"
      "ghostty"
      "hyprland"
      "apps"
    ];
  };
}
