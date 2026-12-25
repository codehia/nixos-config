{ lib, ... }:
{
  den.aspects.music.homeManager = { pkgs, ... }: {
    home.packages = [ pkgs.tauon ];
    xdg.mimeApps.defaultApplications = lib.genAttrs [
      "audio/flac"
      "audio/x-flac"
      "audio/x-flac+ogg"
      "audio/vnd.wave"
      "audio/wav"
      "audio/x-wav"
      "audio/x-aiff"
      "audio/x-ape"
      "audio/x-tta"
      "audio/x-wavpack"
      "audio/x-dsf"
      "audio/x-dff"
      "audio/mp4"
      "audio/x-m4a"
      "audio/x-m4b"
      "audio/aac"
      "audio/mpeg"
      "audio/ogg"
      "audio/x-vorbis+ogg"
      "audio/x-opus+ogg"
      "audio/x-ms-wma"
      "audio/x-mod"
      "audio/x-xm"
      "audio/x-s3m"
      "audio/x-it"
      "audio/x-mtm"
      "audio/x-med"
      "audio/x-669"
      "audio/x-ult"
    ] (_: "tauonmb.desktop");
  };
}
