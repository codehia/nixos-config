{
  den.aspects.vcs.homeManager = { pkgs, ... }: {
    home.packages = [
      (pkgs.stdenv.mkDerivation {
        name = "diffbandit-0.3.0";
        src = pkgs.fetchurl {
          url = "https://github.com/CoreyKaylor/diffbandit/releases/download/v0.3.0/diffbandit-v0.3.0-x86_64-unknown-linux-gnu.tar.gz";
          hash = "sha256-RV79XeeSurBOiI3KdovlmULmNeQY1TrfA8YsNV11tzg=";
        };
        nativeBuildInputs = [ pkgs.autoPatchelfHook ];
        buildInputs = [ pkgs.stdenv.cc.cc.lib ];
        installPhase = "install -Dm755 diffbandit -t $out/bin";
      })
    ];
  };
}
