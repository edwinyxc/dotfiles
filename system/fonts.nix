{ inputs, pkgs, lib, ... }:

let
  dse-typewriter-font = pkgs.stdenvNoCC.mkDerivation {
    name = "dse-typewriter-font";
    dontConfigure = true;
    src = inputs.dse-typewriter-font;
    installPhase = ''
      mkdir -p $out/share/fonts/truetype
      cp $src/ttf/*.ttf $out/share/fonts/truetype/
    '';
    meta = {
      description = "DSE Typewriter monospaced font";
      homepage = "https://github.com/dse/dse-typewriter-font";
      license = lib.licenses.ofl;
    };
  };
in
{
  fonts = {
    fontDir.enable = true;
    enableGhostscriptFonts = true;

    packages = with pkgs; [
      dse-typewriter-font
      font-awesome
      powerline-fonts

      # Document fonts and metric-compatible alternatives.
      carlito
      caladea
      vista-fonts
      helvetica-neue-lt-std
      liberation_ttf

      noto-fonts
      noto-fonts-cjk-serif
      noto-fonts-cjk-sans

      ubuntu-classic
      jetbrains-mono
      anonymousPro
      nerd-fonts.blex-mono
      nerd-fonts.jetbrains-mono
    ];

    fontconfig.defaultFonts = {
      serif = [ "Noto Serif" ];
      sansSerif = [ "Noto Sans" ];
      monospace = [ "DSE Typewriter" ];
    };
  };
}
