# CI and pages

| Workflow | Runs on | Does |
| --- | --- | --- |
| `.github/workflows/ci.yml` | the GitHub mirror | pre-commit, gitleaks over full history, installer eval |
| `.github/workflows/pages.yml` | pushes to `main` on the mirror | builds this book and publishes it to GitHub Pages |
| `.forgejo/workflows/ci.yml` | the Forgejo instance, if its runner is on | the same checks as GitHub's `ci.yml` |

The checks are `.pre-commit-config.yaml`, the same file the local commit hook
runs:

```bash
nix develop -c pre-commit run --all-files
```

The evaluate job evaluates **only the installer**: the real machines read
private art through dotfiles-desktop, and evaluating them would hand a runner
a token for it.

This book is published at <https://1git2clone.github.io/nixos-dotfiles/>. To
preview it:

```bash
nix develop -c sh -c 'mdbook-mermaid install docs && mdbook serve docs'
```
