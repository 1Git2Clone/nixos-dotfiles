{ pkgs, ... }:
{
  home.packages = with pkgs; [
    teams-for-linux

    # Apps
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.gwenview
    kdePackages.kate
    kdePackages.konsole
    kdePackages.okular
    kdePackages.spectacle
    thunar
    thunderbird
    obs-studio
    protonplus
    vinegar
    adw-gtk3
    monocraft

    # Dev
    just
    uv
    ruff
    pnpm
    watchexec
    jdt-language-server
    luau-lsp
    rojo
    git-credential-manager
    nmap
    exiftool
    img2pdf
  ];
}
