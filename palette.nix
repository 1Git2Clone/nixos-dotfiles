# dotfiles-term's palette, for what only a rebuild can colour: stylix's
# base16 (boot, TTY) and the greeter. The desktop itself recolours live off
# the user's own copy; this is the seed it starts from.
{ lib, inputs }:
let
  scheme = lib.importJSON "${inputs.dotfiles-desktop.inputs.dotfiles-term}/palette/scheme.json";
  inherit (scheme) colours;
in
{
  inherit colours;
  inherit (scheme) mode name;
  hex = lib.mapAttrs (_: v: "#${v}") colours;

  # base16's slots by the scheme's own semantics; the slot meanings are in
  # the comment column.
  base16 = {
    system = "base16";
    inherit (scheme) name;
    author = "caelestia";
    variant = scheme.mode;
    palette = {
      base00 = colours.base; # default background
      base01 = colours.surface0; # lighter background, status bars
      base02 = colours.surface1; # selection background
      base03 = colours.overlay2; # comments, invisibles
      base04 = colours.subtext1; # dark foreground
      base05 = colours.text; # default foreground
      base06 = colours.rosewater; # light foreground
      base07 = colours.term15; # light background
      base08 = colours.red; # variables, errors
      base09 = colours.peach; # integers, constants
      base0A = colours.yellow; # classes, search highlight
      base0B = colours.green; # strings
      base0C = colours.mauve; # support, escapes
      base0D = colours.primary; # functions, headings
      base0E = colours.maroon; # keywords
      base0F = colours.term5; # deprecated
    };
  };
}
