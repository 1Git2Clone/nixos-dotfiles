{
  description = "hutao's NixOS machines: the system, and the user packages under dotfiles-desktop's home";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The home: dotfiles-term's terminal and dotfiles-desktop's desktop, on
    # this nixpkgs so the user packages and the system share one store.
    # Locked to a revision: a push there needs `nix flake update dotfiles-desktop`.
    dotfiles-desktop = {
      url = "git+https://git.hu-tao.dev/hutao/dotfiles-desktop?ref=main";
      inputs.dotfiles-term.inputs.nixpkgs.follows = "nixpkgs";
      inputs.dotfiles-term.inputs.home-manager.follows = "home-manager";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    # Boot, the TTY and the greeter: what only a rebuild can recolour.
    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Update the compositor and capture plugin together; nixpkgs updates must
    # not silently change the ABI of the compositor running this plugin.
    hyprland.url = "github:hyprwm/Hyprland/v0.57.0";
    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture/v0.6.0-v0.57.0";
      inputs.hyprland.follows = "hyprland";
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Sober is Flatpak-only by upstream's choice.
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    # Not in nixpkgs. Pinned to tags: both release often, and the agents'
    # config names their binaries.
    codebase-memory-mcp = {
      url = "github:DeusData/codebase-memory-mcp/v0.12.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    workmux = {
      url = "github:raine/workmux/v0.1.283";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # caelestia-tab's native helper and Zen's live colours (lib.wrapZen).
    caelestia-tab = {
      url = "git+https://git.hu-tao.dev/hutao/caelestia-tab?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      dotfiles-desktop,
      deploy-rs,
      ...
    }:
    let
      system = "x86_64-linux";
      inherit (nixpkgs) lib;
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      # Every machine is a list of roles: modules/ for the system, home/ and
      # dotfiles-desktop's for the home.
      hosts = import ./hosts;

      mkSystem =
        name: host:
        lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./modules
            ./hosts/${name}
            {
              networking.hostName = name;
              dotfiles.roles = lib.genAttrs host.system (_: true);
            }
          ];
        };

      mkHome =
        name: host:
        dotfiles-desktop.lib.mkHome {
          inherit pkgs;
          roles = host.home;
          modules = [
            ./home
            inputs.nix-flatpak.homeManagerModules.nix-flatpak
            {
              # The system it runs on, for the packages both must agree on
              # (the compositor) and names they share (the cursor).
              _module.args = {
                flake = inputs;
                osConfig = self.nixosConfigurations.${name}.config;
              };
            }
          ]
          ++ lib.optional (builtins.pathExists ./hosts/${name}/home.nix) ./hosts/${name}/home.nix;
        };

      homes = lib.mapAttrs mkHome hosts;
      switches = lib.mapAttrs (name: dotfiles-desktop.lib.mkSwitch "switch-${name}") homes;

      # `nix run .#switch`: this machine's home, by its hostname.
      switch = pkgs.writeShellApplication {
        name = "switch";
        text = ''
          host=$(cat /proc/sys/kernel/hostname)
          case $host in
          ${lib.concatMapAttrsStringSep "\n" (n: s: "  ${n}) exec ${lib.getExe s} \"$@\" ;;") switches}
            *) echo "No home for $host in hosts/default.nix." >&2; exit 1 ;;
          esac
        '';
      };

      # The crate's source fetch 403s on the pinned revision, and the lib
      # embeds that binary in the closure. Upstream's documented workaround:
      # lib from the flake, binary from nixpkgs.
      deployPkgs = import nixpkgs {
        inherit system;
        overlays = [
          deploy-rs.overlays.default
          (_: super: {
            deploy-rs = {
              inherit (pkgs) deploy-rs;
              inherit (super.deploy-rs) lib;
            };
          })
        ];
      };

      lintTools = with pkgs; [
        pre-commit
        nixfmt
        statix
        deadnix
        git
        gitleaks
        shellcheck
        shfmt
        markdownlint-cli
        mdbook
        mdbook-mermaid
      ];
    in
    {
      nixosConfigurations = lib.mapAttrs mkSystem hosts // {
        # The installer image the rehearsal boots.  nix build .#installer-iso
        installer = lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/installer ];
        };
      };

      homeConfigurations = homes;

      packages.${system} = {
        installer-iso = self.nixosConfigurations.installer.config.system.build.isoImage;
        inherit (self.nixosConfigurations.hutao-vm.config.system.build) vm;
        # The CLI that formats the disk, pinned to the same input as the
        # module that describes the layout.
        inherit (inputs.disko.packages.${system}) disko;
        laptop = self.nixosConfigurations.hutao-laptop.config.system.build.toplevel;
        desktop = self.nixosConfigurations.hutao-desktop.config.system.build.toplevel;
        default = self.packages.${system}.installer-iso;
      };

      apps.${system} = {
        switch = {
          type = "app";
          program = lib.getExe switch;
        };
        # Boot the desktop VM.
        vm = {
          type = "app";
          program = "${self.packages.${system}.vm}/bin/run-hutao-vm-vm";
        };
        install-test = {
          type = "app";
          program = lib.getExe (
            pkgs.writeShellApplication {
              name = "install-test";
              # OVMF found at runtime, so this works on non-NixOS hosts.
              runtimeInputs = with pkgs; [
                qemu
                socat
                openssh
                rsync
                imagemagick
              ];
              text = builtins.readFile ./vm/install-test.sh;
            }
          );
        };
      };

      devShells.${system} = {
        default = pkgs.mkShell {
          packages =
            lintTools
            ++ (with pkgs; [
              sops
              age
              ssh-to-age
              mkpasswd
              nixd
              qemu
              socat
              # Qualified: a bare `deploy-rs` resolves to the flake input.
              pkgs.deploy-rs
            ]);
        };
        # What CI enters.
        ci = pkgs.mkShell { packages = lintTools; };
      };

      # Remote deploys over Tailscale SSH. sshUser = "root" on purpose: the
      # tailnet ACL is the credential, so security.sudo.wheelNeedsPassword stays
      # true and access is revocable from the admin console rather than from
      # the machine. magicRollback rolls back a deploy that cuts the link it
      # was made over.
      deploy.nodes.hutao-laptop = {
        hostname = "hutao-laptop";
        sshUser = "root";
        sshOpts = [
          "-o"
          "StrictHostKeyChecking=accept-new"
        ];
        magicRollback = true;
        autoRollback = true;
        profiles.system = {
          user = "root";
          path = deployPkgs.deploy-rs.lib.activate.nixos self.nixosConfigurations.hutao-laptop;
        };
      };

      checks.${system} = deployPkgs.deploy-rs.lib.deployChecks self.deploy // {
        inherit switch;
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
