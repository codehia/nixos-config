# Per-language definitions: packages, formatters, and linters.
# Consumed by nvim.nix to compose extraPackages and expose metadata to Lua.
{ pkgs }:
{
  general = {
    packages = with pkgs; [
      lazygit
      git
      ripgrep
      fd
      fortune
      cowsay
      universal-ctags
      gnumake
      gcc
      gh
      shfmt
      shellcheck
      markdownlint-cli
      mermaid-cli # mmdc for snacks.image mermaid rendering
      imagemagick # snacks.image conversion for non-PNG images
      djlint
      yamllint
      actionlint
      yaml-language-server
      bash-language-server
      sqls
    ];
    formatters = {
      sh = [ "shfmt" ];
      markdown = [ "markdownlint" ];
      htmldjango = [ "djlint" ];
    };
    linters = {
      htmldjango = [ "djlint" ];
      sh = [ "shellcheck" ];
      bash = [ "shellcheck" ];
      fish = [ "fish" ];
      # config-gated in coding.lua: silent unless the repo has a config
      markdown = [ "markdownlint" ];
      yaml = [
        "yamllint" # config-gated
        "actionlint" # path-gated: .github/workflows only
      ];
    };
  };

  lua = {
    packages = with pkgs; [
      lua-language-server
      stylua
      selene
      luajitPackages.luacheck
    ];
    formatters = {
      lua = [ "stylua" ];
    };
    linters = {
      # both config-gated in coding.lua; first with a config wins
      lua = [
        "selene"
        "luacheck"
      ];
    };
  };

  nix = {
    packages = with pkgs; [
      nixd
      nixfmt
      statix
      deadnix
    ];
    formatters = {
      nix = [ "nixfmt" ];
    };
    linters = {
      nix = [
        "statix"
        "deadnix"
      ];
    };
  };

  python = {
    packages = with pkgs; [
      basedpyright
      ruff
    ];
    formatters = {
      python = [
        "ruff_organize_imports"
        "ruff_format"
      ];
    };
    linters = {
      python = [ "ruff" ];
    };
  };

  typescript = {
    packages = with pkgs; [
      typescript-language-server
      prettier
      eslint_d
      biome
    ];
    formatters = {
      javascript = [
        "biome"
        "prettier"
      ];
      typescript = [
        "biome"
        "prettier"
      ];
      javascriptreact = [
        "biome"
        "prettier"
      ];
      typescriptreact = [
        "biome"
        "prettier"
      ];
      json = [ "prettier" ];
      yaml = [ "prettier" ];
    };
    linters = {
      javascript = [
        "biomejs"
        "eslint_d"
      ];
      typescript = [
        "biomejs"
        "eslint_d"
      ];
      javascriptreact = [
        "biomejs"
        "eslint_d"
      ];
      typescriptreact = [
        "biomejs"
        "eslint_d"
      ];
    };
  };

  go = {
    packages = with pkgs; [
      gopls
      delve
      golangci-lint
      gofumpt
      go
    ];
    formatters = {
      go = [ "gofumpt" ];
    };
    linters = {
      go = [ "golangcilint" ];
    };
  };

  rust = {
    packages = with pkgs; [
      rust-analyzer
      rustfmt
      clippy
      rustc # lspconfig's rust_analyzer root_dir calls `rustc --print sysroot`
      cargo
    ];
    formatters = {
      rust = [ "rustfmt" ];
    };
    linters = { }; # rust-analyzer runs clippy on save (check.command in lsp.lua)
  };

  astro = {
    packages = with pkgs; [
      astro-language-server
    ];
    formatters = {
      astro = [
        "biome"
        "prettier"
      ];
    };
    linters = { };
  };

  latex = {
    packages = with pkgs; [
      texlab
      latexrun
      biber
      bibtex-tidy
    ];
    formatters = {
      bib = [ "bibtex-tidy" ];
    };
    linters = { };
  };

  c = {
    packages = with pkgs; [
      clang-tools # clangd, clang-format, clang-tidy
    ];
    formatters = {
      c = [ "clang-format" ];
      cpp = [ "clang-format" ];
    };
    linters = { }; # clangd runs clang-tidy diagnostics itself
  };

  qml = {
    packages = with pkgs; [
      kdePackages.qtdeclarative # qmlls, qmlformat, qmllint
    ];
    formatters = {
      qml = [ "qmlformat" ];
    };
    linters = { }; # qmlls already reports qmllint diagnostics
  };

  csharp = {
    packages = with pkgs; [ roslyn-ls ]; # Microsoft's server (VS Code C#); handles large solutions
    formatters = { };
    linters = { };
  };

  web = {
    packages = with pkgs; [
      vscode-langservers-extracted # cssls, jsonls, html
      tailwindcss-language-server
    ];
    formatters = { };
    linters = { };
  };

  powershell = {
    packages = with pkgs; [
      powershell # pwsh, runs powershell-editor-services
      powershell-editor-services
    ];
    formatters = { };
    linters = { };
  };

  scheme = {
    packages = with pkgs; [
      mitscheme # conjure's default scheme REPL (client/scheme/stdio)
    ];
    formatters = { };
    linters = { };
  };
}
