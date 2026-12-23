# Not a module: values sddm.nix and stylix.nix import. The palette, and the
# cursor stylix, the greeter and weston each read back. The cursor packs are
# dotfiles-desktop's, from its private assets input.
{
  pkgs,
  lib,
  inputs,
  ...
}:
let
  desktop = inputs.dotfiles-desktop;
  assets = desktop.inputs.dotfiles-assets;
  name = "Hutao-Cursor";
in
{
  palette = import ../../palette.nix { inherit lib inputs; };
  inherit assets;
  cursor = {
    inherit name;
    package = (pkgs.callPackage "${desktop}/pkgs/cursors.nix" { thirdParty = assets; }).${name};
    size = 24;
  };
}
