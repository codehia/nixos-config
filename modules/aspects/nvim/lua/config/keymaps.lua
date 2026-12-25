vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Moves Line Down' })
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Moves Line Up' })

local function scroll_centered(key, center)
  return function()
    local count = vim.v.count > 0 and vim.v.count or ''
    local keys = vim.api.nvim_replace_termcodes(key, true, true, true)
    local ok, err = pcall(vim.cmd.normal, { count .. keys, bang = true })
    if not ok then
      vim.notify(err:gsub('^Vim:', ''), vim.log.levels.ERROR)
      return
    end
    if _G.MiniAnimate then
      MiniAnimate.execute_after('scroll', 'normal! ' .. center)
    else
      vim.cmd('normal! ' .. center)
    end
  end
end
vim.keymap.set('n', '<C-d>', scroll_centered('<C-d>', 'zz'), { desc = 'Scroll Down' })
vim.keymap.set('n', '<C-u>', scroll_centered('<C-u>', 'zz'), { desc = 'Scroll Up' })
vim.keymap.set('n', 'n', scroll_centered('n', 'zvzz'), { desc = 'Next Search Result' })
vim.keymap.set('n', 'N', scroll_centered('N', 'zvzz'), { desc = 'Previous Search Result' })

vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.keymap.set('n', '<M-h>', '<cmd>vertical resize -5<cr>', { desc = 'Narrow window' })
vim.keymap.set('n', '<M-l>', '<cmd>vertical resize +5<cr>', { desc = 'Widen window' })
vim.keymap.set('n', '<M-j>', '<cmd>resize -3<cr>', { desc = 'Shorten window' })
vim.keymap.set('n', '<M-k>', '<cmd>resize +3<cr>', { desc = 'Heighten window' })

vim.keymap.set('n', '<S-h>', ':bprevious<CR>', { desc = 'Previous buffer', silent = true })
vim.keymap.set('n', '<S-l>', ':bnext<CR>', { desc = 'Next buffer', silent = true })
vim.keymap.set('n', '<leader>bb', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })
vim.keymap.set('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Delete Buffer' })

vim.keymap.set('i', '<C-p>', '<C-r><C-p>+', { silent = true, desc = 'Paste from clipboard from within insert mode' })

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set({ 'n', 'i', 'v' }, '<left>', '<cmd>echo "Use h to move!!"<CR>')
vim.keymap.set({ 'n', 'i', 'v' }, '<right>', '<cmd>echo "Use l to move!!"<CR>')
vim.keymap.set({ 'n', 'i', 'v' }, '<up>', '<cmd>echo "Use k to move!!"<CR>')
vim.keymap.set({ 'n', 'i', 'v' }, '<down>', '<cmd>echo "Use j to move!!"<CR>')

local function close_all_folds()
  vim.api.nvim_exec2('%foldc!', { output = false })
end
local function open_all_folds()
  vim.api.nvim_exec2('%foldo!', { output = false })
end
vim.keymap.set('n', 'zR', open_all_folds, { desc = 'Open all folds' })
vim.keymap.set('n', 'zM', close_all_folds, { desc = 'Close all folds' })

vim.keymap.set({ 'i', 'x', 'n', 's' }, '<C-s>', '<cmd>w<cr><esc>', { desc = 'Save File' })

vim.keymap.set('n', '<leader>fn', '<cmd>enew<cr>', { desc = 'New File' })

vim.keymap.set('n', '<leader>qq', '<cmd>qa<cr>', { desc = 'Quit All' })

vim.keymap.set('n', '<leader>tu', function()
  vim.cmd.packadd('nvim.undotree')
  vim.cmd.Undotree()
end, { desc = '[T]oggle [U]ndotree' })
