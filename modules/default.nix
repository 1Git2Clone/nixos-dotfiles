# The system roles. Each file here, or directory with a default.nix-free set
# of files, is one role named after it, off unless a host in
# hosts/default.nix lists it. A role's file is a plain module body (no
# imports or options), merged in only when the role is on; a directory's
# files are merged together, and its _args.nix (if any) adds module
# arguments they share.
#
# The modules the roles configure are imported for every host, since imports
# cannot depend on config.
{
  config,
  lib,
  inputs,
  ...
}@moduleArgs:
let
  # What a role's file is called with: the module arguments, pkgs among
  # them (only what a module names is passed in by default).
  args = moduleArgs // {
    inherit (config._module.args) pkgs;
  };

  roleFiles = lib.filterAttrs (
    name: type: name != "default.nix" && (type == "directory" || lib.hasSuffix ".nix" name)
  ) (builtins.readDir ./.);

  roleName = lib.removeSuffix ".nix";

  load =
    extra: path:
    let
      m = import path;
    in
    if lib.isFunction m then m (args // extra) else m;

  body =
    name: type:
    if type == "directory" then
      let
        dir = ./. + "/${name}";
        extra = if builtins.pathExists (dir + "/_args.nix") then import (dir + "/_args.nix") args else { };
        files = lib.filter (f: lib.hasSuffix ".nix" f && !lib.hasPrefix "_" f) (
          lib.attrNames (builtins.readDir dir)
        );
      in
      lib.mkMerge (map (f: load extra (dir + "/${f}")) files)
    else
      load { } (./. + "/${name}");
in
{
  imports = [
    inputs.sops-nix.nixosModules.sops
    inputs.disko.nixosModules.disko
    inputs.stylix.nixosModules.stylix
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  options.dotfiles.roles = lib.mapAttrs' (
    name: _:
    lib.nameValuePair (roleName name) (
      lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether this host gets the ${roleName name} role.";
      }
    )
  ) roleFiles;

  config = lib.mkMerge (
    lib.mapAttrsToList (
      name: type: lib.mkIf config.dotfiles.roles.${roleName name} (body name type)
    ) roleFiles
  );
}
