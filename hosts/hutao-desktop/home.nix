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
    blender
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

  # blender-mcp's Blender side; enable it once in Preferences > Add-ons.
  # Pinned to the commit that ships mcp-for-blender 2.7.1, the server in
  # dotfiles-term's MCP catalog.
  home.file.".config/blender/${pkgs.lib.versions.majorMinor pkgs.blender.version}/scripts/addons/blender_mcp.py".source =
    pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/ahujasid/blender-mcp/b4b723bbe1f26c3c24ac14802c31eabddc50b0d9/addon.py";
      hash = "sha256-ojsJ60takc3k3hN8xDnKOipOYbnFHTqSYuKokvMJzIA=";
    };
}
