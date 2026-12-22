{
  den.aspects.shell-tools = {
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          glow
          jq
          ripgrep
          yq-go
        ];
      };
  };
}
