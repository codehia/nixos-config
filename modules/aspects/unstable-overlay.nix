{ den, inputs, ... }:
let
  unstableOverlay = final: _: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (final.stdenv.hostPlatform) system;
      # Allow unfree unstable packages.
      inherit (final) config;
    };
  };
in
{
  den = {
    aspects.unstable-overlay.nixos.nixpkgs.overlays = [ unstableOverlay ];
    schema.host.includes = [ den.aspects.unstable-overlay ];
  };
}
