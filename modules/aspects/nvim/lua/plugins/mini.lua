--[[
————————————————————————————————————————————————————————————
—— Mini — starter, statusline, pairs, icons, ai, surround ——
————————————————————————————————————————————————————————————
]]

return {
  'mini.nvim',
  lazy = false,
  after = function()
    -- Mini.starter for start screen
    local starter = require('mini.starter')
    -- header as a function: only runs when the starter actually opens (not on
    -- `nvim file`); cached because the starter re-renders on resize/BufEnter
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

    -- Mini.statusline — layout via the documented config.content.active.
    -- MiniStatuslineMacro / MiniStatuslineSearch colours live in rose-pine's
    -- highlight_groups (plugins/ui.lua) so they survive :colorscheme reloads.
    local statusline = require('mini.statusline')

    local function section_macro()
      local reg = vim.fn.reg_recording()
      return reg ~= '' and ('@' .. reg) or ''
    end

    -- Built-in section: handles searchcount() returning {} (no previous pattern),
    -- errors from partial patterns (e.g. E54), and timeouts.
    local function section_search()
      local s = statusline.section_searchcount({ trunc_width = 0 })
      return s ~= '' and ('[%s]'):format(s) or ''
    end

    statusline.setup({ -- use_icons defaults to true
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
            '%<', -- Mark general truncate point
            { hl = 'MiniStatuslineFilename', strings = { filename } },
            '%=', -- End left alignment
            { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
            { hl = 'MiniStatuslineSearch', strings = { section_search() } },
            { hl = mode_hl, strings = { '%2l:%-2v' } }, -- line:column
          })
        end,
      },
    })

    -- Mini.pairs for auto-pairing brackets
    require('mini.pairs').setup()

    -- Mini.icons
    require('mini.icons').setup()
    -- Serve require('nvim-web-devicons') for plugins that use it (diffview, telescope, ...)
    MiniIcons.mock_nvim_web_devicons()

    -- Mini.ai for better text objects
    require('mini.ai').setup({
      n_lines = 500,
      -- 'cover' (upstream-recommended): never pick a same-line "next" match over an
      -- enclosing multi-line one; use iN(/aN( and il(/al( for next/last explicitly.
      -- https://github.com/nvim-mini/mini.nvim/issues/2537
      search_method = 'cover',
      -- an/in are nvim 0.12 built-in incremental selection; keep them free
      mappings = { around_next = 'aN', inside_next = 'iN' },
    })

    -- Mini.surround for surround operations
    require('mini.surround').setup()

    -- Mini.animate for animating movements
    -- unit='total' keeps duration fixed regardless of distance (the default is
    -- 20ms *per step*, which crawls on long scrolls). Scroll timing caps each
    -- step at 10ms so holding j/k at the window edge doesn't outrun the
    -- animation (:h MiniAnimate.config.scroll)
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
      resize = { enable = false }, -- stalls at mid-height on rapid resizes (tmux zoom)
      open = { timing = quad_out },
      close = { timing = quad_out },
    })
  end,
}
