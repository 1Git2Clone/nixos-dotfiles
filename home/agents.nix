# The coding agents and the MCP servers dotfiles-term's agents role
# configures and runs.
{
  config,
  lib,
  pkgs,
  flake,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;

  # Claude Code only reads user-scope servers from ~/.claude.json, which is
  # mutable state, so the declarative ~/.claude/.mcp.json is passed by flag.
  claude-code = pkgs.symlinkJoin {
    name = "claude-code-mcp";
    paths = [ (pkgs.callPackage ../pkgs/claude-code.nix { }) ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude --add-flags '--mcp-config "$HOME/.claude/.mcp.json"'
    '';
  };

  # cursor-cli's bundled node segfaults on anything, `--version` included
  # (2026-10-30), so its code runs on nixpkgs' node instead.
  cursor-agent = pkgs.writeShellScriptBin "cursor-agent" ''
    export CURSOR_INVOKED_AS=cursor-agent
    exec ${pkgs.nodejs_24}/bin/node --use-system-ca ${pkgs.cursor-cli}/share/cursor-agent/index.js "$@"
  '';
in
{
  config = lib.mkIf config.term.roles.agents {
    home.packages = [
      claude-code
      pkgs.opencode
      pkgs.codex
      cursor-agent
      pkgs.pi-coding-agent
      (pkgs.callPackage ../pkgs/grok.nix { }) # xAI's, not nixpkgs' grok-cli
      flake.workmux.packages.${system}.default
      flake.codebase-memory-mcp.packages.${system}.default
      pkgs.playwright-mcp
      pkgs.mcp-proxy
    ];
  };
}
