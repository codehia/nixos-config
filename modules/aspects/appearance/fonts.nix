{

  flake-file.inputs.apple-fonts = {
    url = "github:Lyndeno/apple-fonts.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.fonts = {
    # Home half: the fonts stylix hands to the apps it themes.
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

    nixos =
      { pkgs, inputs', ... }:
      {
        fonts = {
          fontconfig = {
            subpixel.rgba = "rgb";
            defaultFonts.serif = [ "Noto Serif" ];
            localConf = ''
              <?xml version="1.0"?>
              <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
              <fontconfig>
                <!-- Helium pref says "New York"; serve Noto Serif instead -->
                <alias binding="same">
                  <family>New York</family>
                  <prefer>
                    <family>Noto Serif</family>
                  </prefer>
                </alias>

                <!-- Sans-serif: Use SF Pro (macOS default UI font) -->
                <alias>
                  <family>sans-serif</family>
                  <prefer>
                    <family>SF Pro</family>
                    <family>Noto Sans CJK</family>
                    <family>Symbols Nerd Font</family>
                  </prefer>
                </alias>

                <!-- Serif: Noto Serif -->
                <alias>
                  <family>serif</family>
                  <prefer>
                    <family>Noto Serif</family>
                    <family>Noto Serif CJK</family>
                    <family>Symbols Nerd Font</family>
                  </prefer>
                </alias>

                <!-- Monospace: JetBrains Mono with SF Mono fallback -->
                <alias>
                  <family>monospace</family>
                  <prefer>
                    <family>JetBrainsMono Nerd Font</family>
                    <family>SF Mono</family>
                    <family>Symbols Nerd Font</family>
                  </prefer>
                </alias>

                <!-- System UI: SF Pro -->
                <alias>
                  <family>system-ui</family>
                  <prefer>
                    <family>SF Pro</family>
                    <family>Symbols Nerd Font</family>
                  </prefer>
                </alias>

                <!-- Ensure SF Pro renders with macOS-like settings -->
                <match target="font">
                  <test name="family" compare="eq">
                    <string>SF Pro</string>
                  </test>
                  <edit name="fontfeatures" mode="append">
                    <string>tnum</string>
                    <string>ss01</string>
                  </edit>
                </match>

                <!-- Ensure New York renders with proper settings -->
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
