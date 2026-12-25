return {
  'mini.nvim',
  lazy = false,
  after = function()
    local starter = require('mini.starter')
    local header
    starter.setup({
      header = function()
        header = header or vim.fn.system('fortune -s | cowsay')
        return header
      end,
      items = {
        starter.sections.recent_files(5, true, false),
        starter.sections.builtin_actions(),
      },
      content_hooks = {
        starter.gen_hook.adding_bullet(),
        starter.gen_hook.aligning('center', 'center'),
        starter.gen_hook.indexing('all', { 'Builtin actions' }),
        starter.gen_hook.padding(3, 2),
      },
      footer = '',
    })

    local statusline = require('mini.statusline')

    local function section_macro()
      local reg = vim.fn.reg_recording()
      return reg ~= '' and ('@' .. reg) or ''
    end

    local function section_search()
      local s = statusline.section_searchcount({ trunc_width = 0 })
      return s ~= '' and ('[%s]'):format(s) or ''
    end

    statusline.setup({
      content = {
        active = function()
          local mode, mode_hl = statusline.section_mode({ trunc_width = 20000 })
          local git = statusline.section_git({ trunc_width = 40 })
          local filename = statusline.section_filename({ trunc_width = 20000 })
          local ft = vim.bo.filetype
          local fileinfo = (ft ~= '' and MiniIcons) and MiniIcons.get('filetype', ft) or ft

          return statusline.combine_groups({
            { hl = mode_hl, strings = { mode } },
            { hl = 'MiniStatuslineDevinfo', strings = { git } },
            { hl = 'MiniStatuslineMacro', strings = { section_macro() } },
            '%<',
            { hl = 'MiniStatuslineFilename', strings = { filename } },
            '%=',
            { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
            { hl = 'MiniStatuslineSearch', strings = { section_search() } },
            { hl = mode_hl, strings = { '%2l:%-2v' } },
          })
        end,
      },
    })

    require('mini.pairs').setup()

    require('mini.icons').setup()
    MiniIcons.mock_nvim_web_devicons()

    require('mini.ai').setup({
      n_lines = 500,
      search_method = 'cover',
      mappings = { around_next = 'aN', inside_next = 'iN' },
    })

    require('mini.surround').setup()

    local animate = require('mini.animate')
    local quad_out = animate.gen_timing.quadratic({ duration = 100, unit = 'total', easing = 'out' })
    animate.setup({
      cursor = { timing = quad_out },
      scroll = {
        timing = function(_, n)
          return math.min(150 / n, 10)
        end,
        subscroll = animate.gen_subscroll.equal({ max_output_steps = 120 }),
      },
      -- Crashes nvim when tmux zooms.
      resize = { enable = false },
      open = { timing = quad_out },
      close = { timing = quad_out },
    })
  end,
}
