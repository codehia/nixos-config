{

  flake-file.inputs.apple-fonts = {
    url = "github:Lyndeno/apple-fonts.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.fonts = {
    homeManager =
      { pkgs, inputs', ... }:
      let
        apple = inputs'.apple-fonts.packages;
      in
      {
        stylix.fonts = {
          sansSerif = {
            package = apple.sf-pro;
            name = "SF Pro";
          };
          serif = {
            package = pkgs.noto-fonts;
            name = "Noto Serif";
          };
          monospace = {
            package = apple.sf-mono;
            name = "SF Mono";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
        };
      };

    nixos = { pkgs, inputs', ... }: {
      fonts = {
        fontconfig = {
          subpixel.rgba = "rgb";
          defaultFonts.serif = [ "Noto Serif" ];
          localConf = ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <!-- Helium asks for New York -->
              <alias binding="same">
                <family>New York</family>
                <prefer>
                  <family>Noto Serif</family>
                </prefer>
              </alias>

              <alias>
                <family>sans-serif</family>
                <prefer>
                  <family>SF Pro</family>
                  <family>Noto Sans CJK</family>
                  <family>Symbols Nerd Font</family>
                </prefer>
              </alias>

              <alias>
                <family>serif</family>
                <prefer>
                  <family>Noto Serif</family>
                  <family>Noto Serif CJK</family>
                  <family>Symbols Nerd Font</family>
                </prefer>
              </alias>

              <alias>
                <family>monospace</family>
                <prefer>
                  <family>JetBrainsMono Nerd Font</family>
                  <family>SF Mono</family>
                  <family>Symbols Nerd Font</family>
                </prefer>
              </alias>

              <alias>
                <family>system-ui</family>
                <prefer>
                  <family>SF Pro</family>
                  <family>Symbols Nerd Font</family>
                </prefer>
              </alias>

              <match target="font">
                <test name="family" compare="eq">
                  <string>SF Pro</string>
                </test>
                <edit name="fontfeatures" mode="append">
                  <string>tnum</string>
                  <string>ss01</string>
                </edit>
              </match>

              <match target="font">
                <test name="family" compare="eq">
                  <string>New York</string>
                </test>
                <edit name="fontfeatures" mode="append">
                  <string>ss01</string>
                </edit>
              </match>
            </fontconfig>
          '';
        };
        packages =
          with pkgs;
          [
            noto-fonts
            noto-fonts-color-emoji
            noto-fonts-monochrome-emoji
            noto-fonts-cjk-sans
            noto-fonts-cjk-serif
            jetbrains-mono
            nerd-fonts.jetbrains-mono
            nerd-fonts.iosevka
            font-awesome
            material-icons
            nerd-fonts.symbols-only
            powerline-fonts
          ]
          ++ (with inputs'.apple-fonts.packages; [
            sf-pro
            sf-mono
            ny
          ]);
      };
    };
  };
}
