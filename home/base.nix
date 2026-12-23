# The shell's tools and the editor's toolchain: what dotfiles-term's base
# role calls.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.term.roles.base {
    home.packages = with pkgs; [
      tmux
      git
      git-lfs
      gh
      # bw: the zshrc's bwu unlocks it for one terminal.
      bitwarden-cli
      forgejo-cli # fj
      ghq
      fzf
      zoxide
      jq
      ripgrep
      lsd
      starship
      lazygit
      fastfetch
      atuin
      btop
      wget
      zip
      unzip
      p7zip
      nano
      python3
      libsecret # secret-tool
      xdg-utils
      ffmpeg

      # dev; cc is clang. Rust links with mold (cargo config).
      clang
      nodejs
      mold

      # The editor, and the toolchain mason cannot install here: its prebuilt
      # binaries want /lib64/ld-linux-x86-64.so.2. lspconfig only enables
      # what is on PATH, so a server missing here silently never attaches.
      neovim
      tree-sitter
      clang-tools
      lua-language-server
      typescript-language-server
      svelte-language-server
      tailwindcss-language-server
      rust-analyzer
      phpactor
      gopls
      bash-language-server
      dockerfile-language-server
      yaml-language-server
      vscode-langservers-extracted
      texlab
      pyright
      python3Packages.jedi-language-server
      nixd
      marksman
      stylua
      isort
      black
      prettier
      ormolu
      rustfmt
      shfmt
      taplo
      texlivePackages.latexindent
      php84Packages.php-cs-fixer
      nixfmt
      go
      markdownlint-cli2
      statix
      hadolint
      hlint
      golangci-lint
      php84Packages.php-codesniffer
      # VimTeX compiles with latexmk. Curated rather than texliveMedium:
      # 530M against 2.7G; a document that wants another package adds it.
      (texlive.withPackages (
        ps: with ps; [
          scheme-basic
          xetex
          latexmk
          fontspec
          polyglossia
          hyphen-bulgarian
          geometry
          amsmath
          booktabs
          tools
          enumitem
          fancyvrb
          listings
          xcolor
          hyperref
          titlesec
          tcolorbox
          tikzfill
          pgf
          pdfcol
          environ
          trimspaces
          etoolbox
        ]
      ))
    ];
  };
}
