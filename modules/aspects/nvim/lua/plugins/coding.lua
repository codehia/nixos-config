-- =============================================================================
-- CODING PLUGINS (LSP, Completion, Formatting, Linting, AI, Debug)
-- =============================================================================

local lzextras = require('lzextras')

return {
  -- ---------------------------------------------------------------------------
  -- Lazydev — improved Lua LSP for neovim config editing
  -- pname: lazydev.nvim
  -- ---------------------------------------------------------------------------
  {
    'lazydev.nvim',
    ft = 'lua',
    after = function()
      require('lazydev').setup()
    end,
  },

  -- ---------------------------------------------------------------------------
  -- blink-cmp — completion engine
  -- pname: blink.cmp
  -- ---------------------------------------------------------------------------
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
          ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
          ['<C-e>'] = { 'hide' },
          ['<C-y>'] = { 'select_and_accept' },
          ['<C-p>'] = { 'select_prev', 'fallback' },
          ['<C-n>'] = { 'select_next', 'fallback' },
          ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
          ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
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
        appearance = {
          use_nvim_cmp_as_default = true,
          nerd_font_variant = 'mono',
        },
        -- preset wires expand/active/jump AND sources the luasnip registry;
        -- the default snippets source only reads VSCode-JSON from rtp and
        -- never sees ls.add_snippets() entries (config/snippets.lua)
        snippets = { preset = 'luasnip' },
        sources = {
          default = { 'lsp', 'snippets', 'buffer' },
          providers = {
            snippets = {},
            buffer = {
              opts = {
                -- Load completions from all normal buffers (filters out neo-tree, etc.)
                get_bufnrs = function()
                  return vim.tbl_filter(function(bufnr)
                    return vim.bo[bufnr].buftype == ''
                  end, vim.api.nvim_list_bufs())
                end,
              },
            },
          },
        },
        -- window borders: nil = use vim.o.winborder (blink config/shared.lua)
        completion = {
          menu = {
            draw = {
              components = {
                kind_icon = {
                  text = function(ctx)
                    local cat = ctx.source_name == 'Path' and 'file' or 'lsp'
                    local icon = require('mini.icons').get(cat, cat == 'file' and ctx.label or ctx.kind)
                    return icon .. ctx.icon_gap
                  end,
                  highlight = function(ctx)
                    local cat = ctx.source_name == 'Path' and 'file' or 'lsp'
                    local _, hl = require('mini.icons').get(cat, cat == 'file' and ctx.label or ctx.kind)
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

  -- ---------------------------------------------------------------------------
  -- LuaSnip — snippet engine (provides snippet source for blink-cmp)
  -- pname: luasnip
  -- Load immediately (lazy = false) to ensure availability before blink.cmp
  -- ---------------------------------------------------------------------------
  {
    'luasnip',
    lazy = false,
    after = function()
      local ls = require('luasnip')
      -- Load friendly-snippets using the recommended lazy_load() method
      require('luasnip.loaders.from_vscode').lazy_load()

      ls.config.set_config({
        history = true,
        updateevents = 'TextChanged,TextChangedI',
        enable_autosnippets = true,
      })

      -- Custom snippets (singleton, den aspect skeletons, lze specs, ...)
      require('config.snippets')
    end,
  },

  -- ---------------------------------------------------------------------------
  -- Rulebook — insert ignore comments / look up rule docs for diagnostics
  -- pname: nvim-rulebook
  -- ---------------------------------------------------------------------------
  {
    'nvim-rulebook',
    after = function()
      -- no-space bracket style to match hand-written comments and pyright docs;
      -- merge detection only recognizes comments matching the configured template.
      -- Both keys needed: basedpyright aliases Pyright by table ref in defaults,
      -- partial override on Pyright alone would not propagate.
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

  -- ---------------------------------------------------------------------------
  -- Conform — format on save
  -- pname: conform.nvim
  -- ---------------------------------------------------------------------------
  {
    'conform.nvim',
    -- keys/cmd make <leader>cf and :Format exist before the first save
    -- (conform's "Lazy loading with lazy.nvim" recipe)
    event = 'BufWritePre',
    cmd = { 'ConformInfo', 'Format' },
    keys = {
      lzextras.key2spec('n', '<leader>cf', function()
        require('conform').format({ async = true })
      end, { desc = '[C]ode [F]ormat' }),
      -- visual goes through :Format: conform's own visual-range detection ends one
      -- char short of the line, so range formatters (stylua) skip the last line
      lzextras.key2spec('x', '<leader>cf', ':Format<CR>', { desc = '[C]ode [F]ormat selection', silent = true }),
    },
    after = function()
      -- Nix-provided { ft = { formatter, ... } } (_lang-defs.nix)
      local formatters_by_ft = vim.deepcopy(nix_info('formatters') or {})
      -- biome only runs in projects with a biome.json (require_cwd below);
      -- otherwise fall through to prettier. Never run both.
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
          rustfmt = { require_cwd = true },
          djlint = { require_cwd = true },
        },
      })

      -- conform recipe "Format command" (supports a range)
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

  -- ---------------------------------------------------------------------------
  -- nvim-lint — async linting (dynamic from Nix)
  -- pname: nvim-lint
  -- ---------------------------------------------------------------------------
  {
    'nvim-lint',
    event = 'BufReadPost',
    after = function()
      local lint = require('lint')

      -- Build linters_by_ft from Nix-provided metadata
      local linters_by_ft = {}
      local linters_info = nix_info('linters')
      if type(linters_info) == 'table' then
        for ft, lints in pairs(linters_info) do
          linters_by_ft[ft] = lints
        end
      end
      lint.linters_by_ft = linters_by_ft

      -- Gate table for linters that are noisy/opinionated without a project
      -- config. This is a LOOKUP, not a run list: resolve() only ever walks
      -- linters_by_ft[current filetype] and consults this table per name —
      -- lua entries are never touched for js buffers, etc.
      --
      -- Semantics per linter in the ft list (order matters):
      --   * not in this table  -> always runs (shellcheck, statix, ...)
      --   * in this table      -> runs only when one of its config files is
      --     found upward from the buffer; the FIRST gated linter that matches
      --     wins and later gated ones are skipped (biome over eslint,
      --     selene over luacheck)
      --   * actionlint         -> special-cased: path-gated on .github/workflows
      --
      -- eslint is gated (not an ungated fallback) so it can't run alongside
      -- biome in biome repos; consequence: a repo with NO js lint config gets
      -- no js linting at all (ts_ls still provides type diagnostics).
      -- Alternative considered: drop the eslint file list and give ungated
      -- linters fallback semantics ("skip if an earlier gated linter matched"
      -- via `if not picked`) — revisit if the list becomes a burden.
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
            -- path-gated: GitHub workflow files only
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

  -- ---------------------------------------------------------------------------
  -- nvim-dap — debug adapter protocol
  -- pname: nvim-dap
  -- ---------------------------------------------------------------------------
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

      require('nvim-dap-virtual-text').setup({
        enabled = true,
        highlight_changed_variables = true,
        show_stop_reason = true,
        virt_text_pos = vim.fn.has('nvim-0.10') == 1 and 'inline' or 'eol',
      })

      dap.listeners.after.event_initialized['dapui_config'] = dapui.open
      dap.listeners.before.event_terminated['dapui_config'] = dapui.close
      dap.listeners.before.event_exited['dapui_config'] = dapui.close
    end,
  },

  -- ---------------------------------------------------------------------------
  -- nvim-dap-go — Go DAP adapter
  -- pname: nvim-dap-go
  -- ---------------------------------------------------------------------------
  {
    'nvim-dap-go',
    on_plugin = { 'nvim-dap' },
    after = function()
      require('dap-go').setup()
    end,
  },

  -- Dependencies loaded by lze before their parent plugins
  { 'nvim-nio', dep_of = { 'nvim-dap-ui' } },
  { 'nvim-dap-ui', dep_of = { 'nvim-dap' } },
  { 'nvim-dap-virtual-text', dep_of = { 'nvim-dap' } },
  { 'friendly-snippets', dep_of = { 'luasnip' } },
}
