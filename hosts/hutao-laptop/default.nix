# Lenovo IdeaPad 1 15AMN7 — Ryzen 3 7320U, Radeon 610M, 16GB, NVMe.
{ inputs, ... }:
{
  imports = with inputs.nixos-hardware.nixosModules; [
    common-cpu-amd
    common-gpu-amd
    common-pc-laptop
    common-pc-laptop-ssd
    (import ../disk-layout.nix (import ./disk.nix))
    ./hardware-configuration.nix
  ];

  # videoDrivers otherwise puts amdgpu in the initrd, and early KMS resets the
  # console mid-passphrase-prompt without redrawing it. Stage 2 loads it after
  # the unlock instead.
  hardware.amdgpu.initrd.enable = false;
  boot.kernelModules = [ "amdgpu" ];

  # Never change after install.
  system.stateVersion = "26.05";
}
