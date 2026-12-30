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
      mermaid-cli
      imagemagick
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
      markdown = [ "markdownlint" ];
      yaml = [
        "yamllint"
        "actionlint"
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
      rustc
      cargo
    ];
    formatters = {
      rust = [ "rustfmt" ];
    };
    linters = { };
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
      clang-tools
    ];
    formatters = {
      c = [ "clang-format" ];
      cpp = [ "clang-format" ];
    };
    linters = { };
  };

  qml = {
    packages = with pkgs; [
      kdePackages.qtdeclarative
    ];
    formatters = {
      qml = [ "qmlformat" ];
    };
    linters = { };
  };

  csharp = {
    packages = with pkgs; [ unstable.roslyn-ls ];
    formatters = { };
    linters = { };
  };

  web = {
    packages = with pkgs; [
      vscode-langservers-extracted
      tailwindcss-language-server
    ];
    formatters = { };
    linters = { };
  };

  powershell = {
    packages = with pkgs; [
      powershell
      powershell-editor-services
    ];
    formatters = { };
    linters = { };
  };

  scheme = {
    packages = with pkgs; [
      mitscheme
    ];
    formatters = { };
    linters = { };
  };
}
