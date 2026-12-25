vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local _nix = require(vim.g.nix_info_plugin_name)
_G.nix_info = function(...)
  return _nix(nil, 'info', ...)
end

require('config.options')
require('config.keymaps')
require('config.autocmds')
require('config.lsp').setup()

-- Autodiscovers files under lua/plugins and generates an import spec for each.
require('lze').load(require('lzextras').mod_dir_to_spec('plugins'))
