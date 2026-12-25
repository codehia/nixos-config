-- Make ]] [[ keys available in all languages.
vim.g.no_python_maps = true
vim.g.no_go_maps = true
vim.g.no_rust_maps = true

vim.wo.number = true
vim.wo.relativenumber = true

vim.o.mouse = ''
vim.o.showmode = false

vim.opt.clipboard = 'unnamedplus'

vim.o.splitright = true
vim.o.splitbelow = true
vim.o.cursorline = true

vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.tabstop = 2
vim.o.cinoptions = 'L0'
vim.o.breakindent = true

vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.wo.signcolumn = 'yes'

vim.o.updatetime = 250
vim.o.timeoutlen = 300

vim.o.completeopt = 'menu,preview,noselect'

vim.opt.list = true
vim.opt.listchars = {
  tab = '| ',
  trail = '.',
  extends = '>',
  precedes = '<',
  nbsp = '+',
}

vim.opt.inccommand = 'split'

vim.opt.scrolloff = 10
vim.opt.laststatus = 3
vim.opt.splitkeep = 'screen'
vim.opt.smoothscroll = true

vim.opt.fillchars = {
  foldopen = '▾',
  foldclose = '▸',
  fold = ' ',
  foldsep = ' ',
  diff = '╱',
  eob = ' ',
}

vim.o.termguicolors = true

vim.wo.wrap = false

vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldtext = ''
vim.opt.foldnestmax = 3
vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99

vim.o.winborder = 'rounded'
