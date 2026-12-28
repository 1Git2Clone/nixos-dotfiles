# The disks as they already were, installed into in place rather than by disko:
#
#   nvme0n1p1  ESP -> /boot
#   nvme0n1p2  LUKS2 "cryptlvm" -> vg0 -> root (btrfs) / swap / home (btrfs)
#   sda3       Windows (NTFS) -> /mnt/windows
#
# The root btrfs holds NixOS as subvolumes @nixos and @nixos-nix.
let
  root = "/dev/disk/by-uuid/2929d459-d22a-4727-ac29-0e1aac21d97a";
  btrfsOpts = [
    "noatime"
    "compress=zstd:1"
    "ssd"
    "space_cache=v2"
  ];
in
{
  boot.initrd.luks.devices.cryptlvm = {
    device = "/dev/disk/by-uuid/0e1da1ef-2627-45dd-b8ba-ecf68a3aace5";
    allowDiscards = true;
  };

  fileSystems = {
    "/" = {
      device = root;
      fsType = "btrfs";
      options = btrfsOpts ++ [ "subvol=@nixos" ];
    };
    "/nix" = {
      device = root;
      fsType = "btrfs";
      options = btrfsOpts ++ [ "subvol=@nixos-nix" ];
      neededForBoot = true;
    };
    "/home" = {
      device = "/dev/disk/by-uuid/914e075f-0d14-4ef3-b61c-6810e3829cb7";
      fsType = "btrfs";
      options = btrfsOpts ++ [ "subvol=@home" ];
    };
    "/boot" = {
      device = "/dev/disk/by-uuid/BAF1-6077";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };
    "/mnt/windows" = {
      device = "/dev/disk/by-uuid/A6F29DD6F29DAAD7";
      fsType = "ntfs3";
      options = [
        "uid=1000"
        "gid=100"
        "windows_names"
        "nofail"
      ];
    };
  };

  # The passphrase prompt waits on a human: without this, stage 1 gives up on
  # the root device after 90s and drops to an emergency shell that is locked.
  boot.initrd.systemd.settings.Manager.DefaultDeviceTimeoutSec = "infinity";

  swapDevices = [ { device = "/dev/vg0/swap"; } ];
  boot.resumeDevice = "/dev/vg0/swap";
}
