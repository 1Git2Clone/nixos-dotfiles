{ pkgs, ... }:
{
  # The viewer for hutao-desktop's Sunshine: this screen as its third monitor.
  home.packages = [ pkgs.moonlight-qt ];

  term.browserProfiles = [ ".config/floorp/wozr4wdp.default" ];
}
