{ pkgs, ... }:
{
  home.packages = [ pkgs.teams-for-linux ];

  term.browserProfiles = [
    ".mozilla/firefox/iz7vhs3z.default"
    ".config/floorp/wozr4wdp.default"
  ];
}
