{
  den,
  inputs,
  lib,
  ...
}:
let
  wlib = inputs.wrappers.lib;

  mkNvim =
    pkgs:
    let
      nvimPkg = pkgs.neovim-unwrapped;

      lzextrasLatest = inputs.lzextras.packages.${pkgs.stdenv.hostPlatform.system}.lzextras-vimPlugin;

      langDefs = import ./_lang-defs.nix { inherit pkgs; };
      enabledLangs = lib.attrNames langDefs;

      runtimePkgs = lib.concatMap (l: langDefs.${l}.packages) enabledLangs;

      formatters = lib.foldl' (
        acc: l: lib.recursiveUpdate acc (langDefs.${l}.formatters or { })
      ) { } enabledLangs;

      linters = lib.foldl' (
        acc: l: lib.recursiveUpdate acc (langDefs.${l}.linters or { })
      ) { } enabledLangs;

    in
    wlib.evalPackage [
      { inherit pkgs; }
      (
        {
          pkgs,
          wlib,
          config,
          ...
        }:
        {
          imports = [ wlib.wrapperModules.neovim ];
          package = nvimPkg;
          inherit runtimePkgs;
          specs = import ./_plugins.nix {
            inherit pkgs lzextrasLatest;
            rulebookPlugin = config.nvim-lib.mkPlugin "nvim-rulebook" inputs.nvim-rulebook;
            diffbanditPlugin = config.nvim-lib.mkPlugin "diffbandit.nvim" inputs.diffbandit-nvim;
          };
          info = {
            nixdExtras.nixpkgs = "import ${pkgs.path} {}";
            powershellBundle = "${pkgs.powershell-editor-services}/lib/powershell-editor-services";
            inherit formatters linters;
          };
          settings = {
            aliases = [ "vim" ];
            config_directory = ./.;
            block_normal_config = true;
          };
          hosts = {
            python3.nvim-host.enable = false;
            node.nvim-host.enable = false;
          };
        }
      )
    ];

  nvimHome = { pkgs, ... }: {
    home = {
      sessionVariables.EDITOR = "nvim";
      packages = [ (mkNvim pkgs) ];
    };
    # Hide nvim from the app launcher.
    xdg.desktopEntries.nvim = {
      name = "Neovim";
      noDisplay = true;
    };
  };
in
{
  flake-file.inputs = {
    wrappers = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    lzextras = {
      url = "github:BirdeeHub/lzextras";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nvim-rulebook = {
      url = "github:chrisgrieser/nvim-rulebook";
      flake = false;
    };
    diffbandit-nvim = {
      url = "github:CoreyKaylor/diffbandit.nvim";
      flake = false;
    };
  };

  den.aspects.nvim = {
    homeManager = nvimHome;
    export.packages = { pkgs, ... }: {
      nvim = mkNvim pkgs;
    };
  };
  den.schema.flake-system.includes = [ den.aspects.nvim.export ];
}
