return {
  {
    'rose-pine',
    lazy = false,
    priority = 1000,
    after = function()
      require('rose-pine').setup({
        variant = 'main',
        highlight_groups = {
          MiniStatuslineMacro = { fg = 'gold', bg = 'overlay', bold = true },
          MiniStatuslineSearch = { fg = 'base', bg = 'gold' },
        },
      })
      vim.cmd.colorscheme('rose-pine')
    end,
  },
  {
    'snacks.nvim',
    lazy = false,
    before = function()
      require('snacks').setup({
        bigfile = {},
        notifier = {},
        quickfile = {},
        input = {},
        image = {},
      })

      vim.keymap.set('n', '<leader>zz', function()
        Snacks.zen()
      end, { desc = '[Z]en mode' })

      vim.keymap.set('n', '<leader>zm', function()
        Snacks.zen.zoom()
      end, { desc = '[Z]oom: [m]aximize split' })

      vim.keymap.set('n', '<leader>gg', function()
        Snacks.lazygit()
      end, { desc = 'Lazygit' })
      vim.keymap.set('n', '<leader>gl', function()
        Snacks.lazygit.log()
      end, { desc = 'Lazygit Log' })
      vim.keymap.set({ 'n', 'v' }, '<leader>gB', function()
        Snacks.gitbrowse()
      end, { desc = 'Git Browse' })
    end,
  },

  {
    'which-key.nvim',
    event = 'DeferredUIEnter',
    after = function()
      require('which-key').setup()
      require('which-key').add({
        { '<leader>b', group = '[B]uffer' },
        { '<leader>c', group = '[C]ode' },
        { '<leader>d', group = '[D]ocument / Debug' },
        { '<leader>f', group = '[F]ile' },
        { '<leader>g', group = '[G]it' },
        { '<leader>h', group = '[H]arpoon' },
        { '<leader>r', group = '[R]ename' },
        { '<leader>s', group = '[S]earch' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>w', group = '[W]orkspace' },
        { '<leader>x', group = 'Diagnostics/Quickfi[x]' },
        { '<leader>m', group = '[M]arkview' },
        { '<leader>z', group = '[Z]en' },
      })
    end,
  },

  {
    'noice.nvim',
    lazy = false,
    after = function()
      require('noice').setup({
        notify = { enabled = false },
        lsp = {
          hover = { enabled = false },
          signature = { enabled = false },
        },
        routes = {
          {
            filter = {
              event = 'lsp',
              kind = 'progress',
              cond = function(message)
                local client = vim.tbl_get(message.opts, 'progress', 'client')
                return client == 'basedpyright'
              end,
            },
            opts = { skip = true },
          },
        },
        presets = {
          bottom_search = true,
          command_palette = true,
          long_message_to_split = true,
        },
      })
    end,
  },

  {
    'indent-blankline.nvim',
    event = 'BufReadPost',
    after = function()
      require('ibl').setup({
        indent = { char = '│', tab_char = '│' },
        scope = { enabled = true, show_start = false, show_end = false },
      })
    end,
  },

  {
    'nvim-navic',
    event = 'DeferredUIEnter',
    after = function()
      require('nvim-navic').setup({
        lsp = { auto_attach = true },
        highlight = true,
        click = true,
      })
      vim.o.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
    end,
  },

  {
    'markview.nvim',
    lazy = false,
    after = function()
      require('markview').setup({
        preview = {
          enable = false,
          icon_provider = 'mini',
        },
      })

      vim.keymap.set('n', '<leader>mt', '<cmd>Markview Toggle<cr>', { desc = '[M]arkview [T]oggle' })
      vim.keymap.set('n', '<leader>ms', '<cmd>Markview splitToggle<cr>', { desc = '[M]arkview [S]plit toggle' })
    end,
  },
  {
    'nvim-highlight-colors',
    lazy = false,
    before = function()
      require('nvim-highlight-colors').setup({})
      vim.keymap.set('n', '<leader>uc', '<cmd>HighlightColors Toggle<cr>', { desc = '[U]I [C]olor highlight toggle' })
    end,
  },
  { 'nui.nvim', dep_of = { 'noice.nvim' } },
}
