# A real install, as opposed to hutao-vm: the bootloader, firmware, the
# secrets and the immutable accounts whose hashes they hold.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Private-flake tokens, by host. Forgejo is the source of truth and GitHub
  # the mirror. Adding a host is one entry here plus one key under `nix:` in
  # secrets.yaml.
  nixTokens = {
    forgejo_token = {
      host = "git.hu-tao.dev";
      login = "hutao";
    };
    github_token = {
      host = "github.com";
      login = "1Git2Clone";
    };
  };

  # `sudo nixos-rebuild` evaluates the flake as root, which has no keyring and
  # no git config, so every private input dies with "could not read
  # Username". Nix hands git+https inputs to git, so a git credential helper
  # is what authenticates them -- `store`, which reads a file and needs no
  # session. Root's own gitconfig, not /etc/gitconfig, which hutao's git
  # would read too.
  rootGitconfig = pkgs.writeText "root-gitconfig" (
    lib.concatMapStringsSep "\n" (token: ''
      [credential "https://${token.host}"]
        helper = store --file=${config.sops.templates."git-credentials".path}
    '') (lib.attrValues nixTokens)
  );
in
{
  boot = {
    loader = {
      limine = {
        enable = true;
        efiSupport = true;
        maxGenerations = 10;
      };
      efi.canTouchEfiVariables = true;
      timeout = 3;
    };
    # services.scx needs 6.12+.
    kernelPackages = pkgs.linuxPackages_latest;
  };

  # Leave this false and nixos-hardware's updateMicrocode mkDefault conflicts
  # with nixos-generate-config's.
  hardware.enableRedistributableFirmware = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  sops = {
    defaultSopsFile = ../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";
    age.keyFile = "/var/lib/sops-nix/key.txt";
    # sops-nix otherwise defaults this from services.openssh.hostKeys -- a key
    # that is not a recipient and does not exist yet at activation.
    age.sshKeyPaths = [ ];

    secrets = {
      # neededForUsers renders to /run/secrets-for-users, the only stage early
      # enough for mutableUsers = false.
      root_password.neededForUsers = true;
      user_password.neededForUsers = true;
      # luks_passphrase is in secrets.yaml but deliberately not declared: it
      # would render the disk's own passphrase on every boot. Only install.sh
      # needs it.
    }
    // lib.mapAttrs' (name: _: lib.nameValuePair "nix/${name}" { }) nixTokens;

    # git's credential-store format, root-only: the tokens never reach the
    # store or a world-readable file.
    templates."git-credentials" = {
      owner = "root";
      mode = "0400";
      content = lib.concatStringsSep "\n" (
        lib.mapAttrsToList (
          name: token: "https://${token.login}:${config.sops.placeholder."nix/${name}"}@${token.host}"
        ) nixTokens
      );
    };
  };

  systemd.tmpfiles.rules = [ "L+ /root/.gitconfig - - - - ${rootGitconfig}" ];

  # The home's secrets (dotfiles-term's secrets role) decrypt with the same
  # age identity, from ~/.sops-nix/key.txt. Copied once, never overwritten, so
  # a key changed by hand there stays. Runs as hutao with the key handed over
  # by LoadCredential (%d is where it lands): root writing into a user-owned
  # directory is a symlink race, which tmpfiles refuses as an unsafe path
  # transition (2026-12-23).
  systemd.services.sops-home-key = {
    wantedBy = [ "multi-user.target" ];
    unitConfig.RequiresMountsFor = "/home/hutao";
    serviceConfig = {
      Type = "oneshot";
      User = "hutao";
      LoadCredential = "key:/var/lib/sops-nix/key.txt";
      ExecStart = "${pkgs.writeShellScript "sops-home-key" ''
        umask 077
        k=/home/hutao/.sops-nix/key.txt
        [ -e "$k" ] || install -D -m 0600 "$1" "$k"
      ''} %d/key";
    };
  };

  # Immutable accounts; hashes from the secrets above. root gets one as the
  # emergency door.
  users.mutableUsers = false;
  users.users.hutao = {
    isNormalUser = true;
    description = "hutao";
    # Not "input": it reads every keystroke on the system without root.
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
    hashedPasswordFile = config.sops.secrets.user_password.path;
    shell = pkgs.zsh;
  };
  users.users.root.hashedPasswordFile = config.sops.secrets.root_password.path;
  security.sudo.wheelNeedsPassword = true;
}
