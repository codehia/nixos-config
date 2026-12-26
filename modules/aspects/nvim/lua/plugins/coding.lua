local lzextras = require('lzextras')

return {
  {
    'lazydev.nvim',
    ft = 'lua',
    after = function()
      require('lazydev').setup()
    end,
  },

  {
    'blink.cmp',
    event = 'InsertEnter',
    after = function()
      vim.keymap.set('n', '<leader>tC', function()
        vim.g.blink_cmp_enabled = vim.g.blink_cmp_enabled == false
        vim.notify('Completion ' .. (vim.g.blink_cmp_enabled == false and 'disabled' or 'enabled'))
      end, { desc = '[T]oggle [C]ompletion' })

      require('blink.cmp').setup({
        enabled = function()
          return vim.g.blink_cmp_enabled ~= false
        end,
        keymap = {
          preset = 'default',
          ['<C-e>'] = { 'hide' },
          ['<C-y>'] = { 'select_and_accept' },
          ['<C-p>'] = { 'select_prev', 'fallback' },
          ['<C-n>'] = { 'select_next', 'fallback' },
          ['<Tab>'] = {
            function()
              local luasnip = require('luasnip')
              if luasnip.locally_jumpable(1) then
                luasnip.jump(1)
                return true
              end
            end,
            'fallback',
          },
          ['<S-Tab>'] = {
            function()
              local luasnip = require('luasnip')
              if luasnip.locally_jumpable(-1) then
                luasnip.jump(-1)
                return true
              end
            end,
            'fallback',
          },
        },
        snippets = { preset = 'luasnip' },
        sources = {
          default = { 'lsp', 'snippets', 'buffer' },
          providers = {
            buffer = {
              opts = {
                get_bufnrs = function()
                  return vim.tbl_filter(function(bufnr)
                    return vim.bo[bufnr].buftype == ''
                  end, vim.api.nvim_list_bufs())
                end,
              },
            },
          },
        },
        completion = {
          menu = {
            draw = {
              components = {
                kind_icon = {
                  text = function(ctx)
                    return require('mini.icons').get('lsp', ctx.kind) .. ctx.icon_gap
                  end,
                  highlight = function(ctx)
                    local _, hl = require('mini.icons').get('lsp', ctx.kind)
                    return hl
                  end,
                },
              },
            },
          },
          documentation = { auto_show = true },
        },
        signature = { enabled = true },
      })
    end,
  },

  {
    'luasnip',
    lazy = false,
    after = function()
      local ls = require('luasnip')
      require('luasnip.loaders.from_vscode').lazy_load()

      ls.setup({
        keep_roots = true,
        link_roots = true,
        link_children = true,
        exit_roots = false,
        update_events = 'TextChanged,TextChangedI',
      })

      require('config.snippets')
    end,
  },

  {
    'nvim-rulebook',
    after = function()
      require('rulebook').setup({
        ignoreComments = {
          Pyright = { comment = '# pyright: ignore[%s]' },
          basedpyright = { comment = '# pyright: ignore[%s]' },
        },
      })
    end,
    keys = {
      {
        '<leader>ci',
        function()
          require('rulebook').ignoreRule()
        end,
        desc = '[C]ode [I]gnore rule',
      },
      {
        '<leader>cL',
        function()
          require('rulebook').lookupRule()
        end,
        desc = '[C]ode rule [L]ookup',
      },
    },
  },

  {
    'conform.nvim',
    event = 'BufWritePre',
    cmd = { 'ConformInfo', 'Format' },
    keys = {
      lzextras.key2spec('n', '<leader>cf', function()
        require('conform').format({ async = true })
      end, { desc = '[C]ode [F]ormat' }),
      lzextras.key2spec('x', '<leader>cf', ':Format<CR>', { desc = '[C]ode [F]ormat selection', silent = true }),
    },
    after = function()
      local formatters_by_ft = vim.deepcopy(nix_info('formatters') or {})
      for _, ft in ipairs({ 'javascript', 'typescript', 'javascriptreact', 'typescriptreact', 'astro' }) do
        if formatters_by_ft[ft] then
          formatters_by_ft[ft].stop_after_first = true
        end
      end

      require('conform').setup({
        notify_on_error = false,
        default_format_opts = { lsp_format = 'fallback' },
        format_on_save = { timeout_ms = 500 },
        formatters_by_ft = formatters_by_ft,
        formatters = {
          biome = { require_cwd = true },
          prettier = { require_cwd = true },
          rustfmt = { require_cwd = true },
          djlint = { require_cwd = true },
        },
      })

      vim.api.nvim_create_user_command('Format', function(args)
        local range = nil
        if args.count ~= -1 then
          local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
          range = { start = { args.line1, 0 }, ['end'] = { args.line2, end_line:len() } }
        end
        require('conform').format({ async = true, range = range })
      end, { range = true, desc = 'Format buffer or range (conform)' })
    end,
  },

  {
    'nvim-lint',
    event = 'BufReadPost',
    after = function()
      local lint = require('lint')

      local linters_by_ft = {}
      local linters_info = nix_info('linters')
      if type(linters_info) == 'table' then
        for ft, lints in pairs(linters_info) do
          linters_by_ft[ft] = lints
        end
      end
      lint.linters_by_ft = linters_by_ft

      local config_gates = {
        biomejs = { 'biome.json', 'biome.jsonc' },
        eslint_d = {
          '.eslintrc',
          '.eslintrc.js',
          '.eslintrc.cjs',
          '.eslintrc.yaml',
          '.eslintrc.yml',
          '.eslintrc.json',
          'eslint.config.js',
          'eslint.config.mjs',
          'eslint.config.cjs',
          'eslint.config.ts',
          'eslint.config.mts',
        },
        selene = { 'selene.toml' },
        luacheck = { '.luacheckrc' },
        markdownlint = {
          '.markdownlint.json',
          '.markdownlint.jsonc',
          '.markdownlint.yaml',
          '.markdownlint.yml',
          '.markdownlintrc',
        },
        yamllint = { '.yamllint', '.yamllint.yaml', '.yamllint.yml' },
      }

      local function resolve(names, bufname)
        local dir = bufname ~= '' and vim.fs.dirname(bufname) or vim.fn.getcwd()
        local to_run, picked = {}, false
        for _, name in ipairs(names) do
          if name == 'actionlint' then
            if bufname:find('%.github/workflows/') then
              table.insert(to_run, name)
            end
          elseif config_gates[name] == nil then
            table.insert(to_run, name)
          elseif not picked and #vim.fs.find(config_gates[name], { upward = true, path = dir }) > 0 then
            table.insert(to_run, name)
            picked = true
          end
        end
        return to_run
      end

      local lint_augroup = vim.api.nvim_create_augroup('lint', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'InsertLeave' }, {
        group = lint_augroup,
        callback = function()
          local names = lint.linters_by_ft[vim.bo.filetype]
          if not names then
            return
          end
          lint.try_lint(resolve(names, vim.api.nvim_buf_get_name(0)))
        end,
      })
    end,
  },

  {
    'nvim-dap',
    keys = {
      lzextras.key2spec('n', '<F5>', function()
        require('dap').continue()
      end, { desc = 'Debug: Start/Continue' }),
      lzextras.key2spec('n', '<F10>', function()
        require('dap').step_over()
      end, { desc = 'Debug: Step Over' }),
      lzextras.key2spec('n', '<F11>', function()
        require('dap').step_into()
      end, { desc = 'Debug: Step Into' }),
      lzextras.key2spec('n', '<F12>', function()
        require('dap').step_out()
      end, { desc = 'Debug: Step Out' }),
      lzextras.key2spec('n', '<leader>db', function()
        require('dap').toggle_breakpoint()
      end, { desc = 'Debug: Toggle Breakpoint' }),
      lzextras.key2spec('n', '<leader>dB', function()
        require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))
      end, { desc = 'Debug: Set Breakpoint' }),
      lzextras.key2spec('n', '<leader>du', function()
        require('dapui').toggle()
      end, { desc = 'Debug: Toggle UI' }),
    },
    after = function()
      local dap = require('dap')
      local dapui = require('dapui')

      dapui.setup({
        icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
        controls = {
          icons = {
            pause = '⏸',
            play = '▶',
            step_into = '⏎',
            step_over = '⏭',
            step_out = '⏮',
            step_back = 'b',
            run_last = '▶▶',
            terminate = '⏹',
            disconnect = '⏏',
          },
        },
      })

      require('nvim-dap-virtual-text').setup({})

      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_exited['dapui_config'] = dapui.close
    end,
  },

  {
    'nvim-dap-go',
    on_plugin = { 'nvim-dap' },
    after = function()
      require('dap-go').setup()
    end,
  },

  { 'nvim-nio', dep_of = { 'nvim-dap-ui' } },
  { 'nvim-dap-ui', dep_of = { 'nvim-dap' } },
  { 'nvim-dap-virtual-text', dep_of = { 'nvim-dap' } },
  { 'friendly-snippets', dep_of = { 'luasnip' } },
}
