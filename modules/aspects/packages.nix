{ den, ... }:
{
  den.aspects.base-packages = {
    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = with pkgs; [
          vim
          wget
        ];
      };

    users.homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          cowsay
          fortune
        ];
        # vim stays as a terminal fallback; hide its launcher entries.
        xdg.desktopEntries = {
          gvim = {
            name = "GVim";
            noDisplay = true;
          };
          vim = {
            name = "Vim";
            noDisplay = true;
          };
        };
      };
  };

  den.schema.user.includes = [
    (den.lib.policy.when ({ host, ... }: host.hasAspect den.aspects.base-packages) {
      includes = [ den.aspects.base-packages.users ];
    })
  ];
}
