# Introduction

The NixOS half of hutao's machines. It installs things and runs the system;
it writes no dotfiles. The config is two other repos, both distro-agnostic:

| Repo | Holds |
| --- | --- |
| [dotfiles-term](https://git.hu-tao.dev/hutao/dotfiles-term) | the shell, tmux, neovim, the agents' config; servers too |
| [dotfiles-desktop](https://git.hu-tao.dev/hutao/dotfiles-desktop) | Hyprland, caelestia, the apps' config and themes, on top of dotfiles-term |
| this one | NixOS: boot, services, the greeter, and every package either of them needs |

So there are two switches, and the everyday one needs no root:

```bash
nix run .#switch                                    # the home: config, user packages, user services
nixos-rebuild switch --sudo --flake .#hutao-laptop  # the system
```

The home is dotfiles-desktop's, built with `lib.mkHome` and this repo's
`home/` added: the packages its roles call, on this flake's nixpkgs. See
[Switching](operations/switching.md).

## The machines

| Machine | What it is |
| --- | --- |
| `hutao-laptop` | IdeaPad 1, Ryzen 3 7320U; NixOS today |
| `hutao-desktop` | Ryzen 5 3600X, RX 5600 XT; on CachyOS with dotfiles-desktop, kept here for a reinstall |
| `hutao-vm` | not a machine: the desktop role under QEMU, for testing |

Each is a list of roles in `hosts/default.nix`; see
[Roles and hosts](architecture/roles.md).

## Conventions

- **The reasoning lives in the code.** The comment at the top of a module
  says why it is the way it is; this book says where things are.
- **A gotcha has a date** when it was learned the hard way.
- **Diagrams are mermaid.**
