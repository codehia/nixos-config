{
  den,
  inputs,
  lib,
  ...
}:
let
  wlib = inputs.wrappers.lib;

  # The wrapped nvim; used by home-manager below and exported as packages.<system>.nvim.
  mkNvim =
    pkgs:
    let
      nvimPkg = pkgs.neovim-unwrapped;

      lzextrasLatest = inputs.lzextras.packages.${pkgs.stdenv.hostPlatform.system}.lzextras-vimPlugin;

      langDefs = import ./_lang-defs.nix { inherit pkgs; };
      enabledLangs = lib.attrNames langDefs;

      # Collect packages from all enabled languages
      runtimePkgs = lib.concatMap (l: langDefs.${l}.packages) enabledLangs;

      # Merge formatter maps across enabled languages
      formatters = lib.foldl' (
        acc: l: lib.recursiveUpdate acc (langDefs.${l}.formatters or { })
      ) { } enabledLangs;

      # Merge linter maps across enabled languages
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
            # postPatch: upstream typo makes multi-rule merge unreachable for
            # sameLine sources (pyright/ruff) — appends a 2nd ignore comment
            # instead of merging. --replace-fail breaks the build when upstream
            # fixes it, signalling the patch can be dropped.
            rulebookPlugin = (config.nvim-lib.mkPlugin "nvim-rulebook" inputs.nvim-rulebook).overrideAttrs (_: {
              postPatch = ''
                substituteInPlace lua/rulebook/diagnostic-actions.lua \
                  --replace-fail 'location == "location"' 'location == "sameLine"'
              '';
            });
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
            python3.nvim-host.enable = false; # no Python remote plugins installed
            node.nvim-host.enable = false; # no Node remote plugins installed
          };
        }
      )
    ];

  nvimHome =
    { pkgs, ... }:
    {
      home = {
        sessionVariables.EDITOR = "nvim"; # yazi, sudoedit, gh, lazygit read it (NixOS default: nano)
        packages = [ (mkNvim pkgs) ];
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
  };

  den.aspects.nvim = {
    homeManager = nvimHome;
    # `nix run .#nvim`: try config changes without a system switch.
    export.packages =
      { pkgs, ... }:
      {
        nvim = mkNvim pkgs;
      };
  };
  den.schema.flake-system.includes = [ den.aspects.nvim.export ];
}
