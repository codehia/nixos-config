# Music player — tauon, the default for audio files.
{ lib, ... }:
{
  den.aspects.music.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.tauon ];
      xdg.mimeApps.defaultApplications = lib.genAttrs [
        "audio/flac"
        "audio/x-flac"
        "audio/x-flac+ogg"
        "audio/vnd.wave" # wav
        "audio/wav"
        "audio/x-wav"
        "audio/x-aiff"
        "audio/x-ape"
        "audio/x-tta"
        "audio/x-wavpack"
        "audio/x-dsf"
        "audio/x-dff"
        "audio/mp4" # m4a
        "audio/x-m4a"
        "audio/x-m4b"
        "audio/aac"
        "audio/mpeg" # mp3
        "audio/ogg"
        "audio/x-vorbis+ogg"
        "audio/x-opus+ogg"
        "audio/x-ms-wma"
        # tracker modules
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
