# nixos-dotfiles

[![CI Icon]][CI Status]&emsp;[![Pages Icon]][Pages Status]&emsp;[![Handbook Icon]][Handbook]&emsp;[![NixOS Icon]][NixOS]

[CI Icon]: https://github.com/1Git2Clone/nixos-dotfiles/actions/workflows/ci.yml/badge.svg
[CI Status]: https://github.com/1Git2Clone/nixos-dotfiles/actions/workflows/ci.yml
[Pages Icon]: https://github.com/1Git2Clone/nixos-dotfiles/actions/workflows/pages.yml/badge.svg
[Pages Status]: https://github.com/1Git2Clone/nixos-dotfiles/actions/workflows/pages.yml
[Handbook Icon]: https://img.shields.io/badge/docs-handbook-7aa2f7
[Handbook]: https://1git2clone.github.io/nixos-dotfiles/
[NixOS Icon]: https://img.shields.io/badge/NixOS-unstable-7aa2f7
[NixOS]: flake.nix

The NixOS half of hutao's machines: the system, and every package the
config needs. The config itself is
[dotfiles-term](https://git.hu-tao.dev/hutao/dotfiles-term) and
[dotfiles-desktop](https://git.hu-tao.dev/hutao/dotfiles-desktop), which work
on any distro; this repo builds dotfiles-desktop's home with its user packages
added.

**The [handbook](https://1git2clone.github.io/nixos-dotfiles/) has the full
documentation.**

## Use

```bash
nix run .#switch                                    # the home, no root: the everyday one
nixos-rebuild switch --sudo --flake .#hutao-laptop  # the system
nix develop -c deploy .#hutao-laptop                # the laptop's system, from another machine
```

## Layout

```text
hosts/default.nix   every machine, as its system and home roles
hosts/<name>/       hardware, disks, and what only that machine has
modules/            system roles: one file (or directory) each
home/               the home's packages and user services, per role
pkgs/               packages nixpkgs lacks or that need patching
```
