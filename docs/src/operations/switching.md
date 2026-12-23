# Switching

## The home

```bash
nix run .#switch
```

Picks this machine's home by hostname and runs dotfiles-term's switch: it
checks the commands the roles need (on the PATH, or in the generation being
activated), lists any file in `$HOME` it would replace and asks once, then
activates. No root. This is the everyday one: config, user packages and user
services all change here.

## The system

```bash
nixos-rebuild switch --sudo --flake .#hutao-laptop
```

For what only root can change: boot, services, drivers, the greeter. Root
evaluates the flake, so private inputs authenticate through the git token
store the `machine` role renders for root; see
[Secrets](../architecture/secrets.md).

## Another machine

deploy-rs drives the laptop's system over Tailscale SSH, with magic
rollback:

```bash
nix develop -c deploy .#hutao-laptop
```

## Updating

```bash
nix flake update                   # everything
nix flake update dotfiles-desktop  # after a push there, or to dotfiles-term
```

dotfiles-desktop follows this flake's nixpkgs, and so does its dotfiles-term,
so one update moves the system and the home together. A change in either
config repo reaches a machine only after a push there and the update here.

To try a local change to either without pushing:

```bash
nix run .#switch --override-input dotfiles-desktop path:../dotfiles-desktop \
  --override-input dotfiles-desktop/dotfiles-term path:../dotfiles-term
```

## GitHub refusing downloads

2026-12-23: GitHub answered every unauthenticated archive download from home
with 403 "Access to this site has been restricted"; with a token it served
them. A token for one command:

```bash
NIX_CONFIG="access-tokens = github.com=$(gh auth token)" nix run .#switch
```
