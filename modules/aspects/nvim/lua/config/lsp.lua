local M = {}

local function on_attach(client, bufnr)
  local map = function(keys, func, desc, mode)
    mode = mode or 'n'
    vim.keymap.set(mode, keys, func, { buffer = bufnr, desc = 'LSP: ' .. desc })
  end

  local has_telescope, telescope = pcall(require, 'telescope.builtin')

  if has_telescope then
    map('gd', telescope.lsp_definitions, '[G]oto [D]efinition')
    map('grr', telescope.lsp_references, '[G]oto [R]eferences')
    map('gI', telescope.lsp_implementations, '[G]oto [I]mplementation')
    map('<leader>D', telescope.lsp_type_definitions, 'Type [D]efinition')
    map('<leader>ds', telescope.lsp_document_symbols, '[D]ocument [S]ymbols')
    map('<leader>ws', telescope.lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
  else
    map('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
    map('gI', vim.lsp.buf.implementation, '[G]oto [I]mplementation')
    map('<leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
    map('<leader>ds', vim.lsp.buf.document_symbol, '[D]ocument [S]ymbols')
    map('<leader>ws', vim.lsp.buf.workspace_symbol, '[W]orkspace [S]ymbols')
  end

  map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'v' })
  map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
  map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  map('gK', vim.lsp.buf.signature_help, 'Signature Documentation')
  map('<leader>cc', vim.lsp.codelens.run, '[C]ode lens run')
  map('<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
  map('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
  map('<leader>wl', function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, '[W]orkspace [L]ist Folders')

  if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
    map('<leader>th', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
    end, '[T]oggle Inlay [H]ints')
  end

  if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
    local highlight_augroup = vim.api.nvim_create_augroup('lsp-highlight-' .. bufnr, { clear = true })
    vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
      buffer = bufnr,
      group = highlight_augroup,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
      buffer = bufnr,
      group = highlight_augroup,
      callback = vim.lsp.buf.clear_references,
    })
    vim.api.nvim_create_autocmd('LspDetach', {
      buffer = bufnr,
      group = highlight_augroup,
      callback = function()
        vim.lsp.buf.clear_references()
        vim.api.nvim_clear_autocmds({ group = highlight_augroup })
      end,
    })
  end
end

M.setup = function()
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),
    callback = function(args)
      if vim.api.nvim_buf_get_name(args.buf):match('^diffview://') then
        vim.schedule(function()
          vim.lsp.buf_detach_client(args.buf, args.data.client_id)
        end)
        return
      end
      on_attach(vim.lsp.get_client_by_id(args.data.client_id), args.buf)
    end,
  })

  vim.lsp.linked_editing_range.enable()
  vim.lsp.on_type_formatting.enable()
  vim.lsp.codelens.enable()
  vim.lsp.document_color.enable(false)

  vim.diagnostic.config({
    float = { source = true },
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float({ bufnr = bufnr, scope = 'cursor', focus = false })
      end,
    },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = '✘',
        [vim.diagnostic.severity.WARN] = '▲',
        [vim.diagnostic.severity.INFO] = '⚑',
        [vim.diagnostic.severity.HINT] = '»',
      },
    },
  })

  vim.lsp.config('lua_ls', {
    settings = { Lua = { diagnostics = { disable = { 'missing-fields' } } } },
  })

  vim.lsp.config('nixd', {
    settings = {
      nixd = {
        nixpkgs = { expr = nix_info('nixdExtras', 'nixpkgs') or 'import <nixpkgs> {}' },
        formatting = { command = { 'nixfmt' } },
        diagnostic = { suppress = { 'sema-escaping-with' } },
      },
    },
  })

  vim.lsp.config('basedpyright', {
    settings = { basedpyright = { analysis = { typeCheckingMode = 'basic' } } },
  })

  vim.lsp.config('rust_analyzer', {
    settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } },
  })

  vim.lsp.config('texlab', {
    settings = {
      texlab = {
        build = { executable = 'latexrun', args = { '%f' } },
        chktex = { onOpenAndSave = true },
      },
    },
  })

  vim.lsp.config('qmlls', {
    cmd = { 'qmlls', '-E' },
    root_markers = { '.qmlls.ini', 'plugin.json', 'CMakeLists.txt', '.git' },
    -- Work around a qmlls 6.12 bug that breaks highlighting.
    on_init = function(client)
      local st = client.server_capabilities.semanticTokensProvider
      if st and type(st.full) == 'table' then
        st.full.delta = false
      end
    end,
  })

  for _, server in ipairs({ 'cssls', 'jsonls', 'html' }) do
    vim.lsp.config(server, { init_options = { provideFormatter = false } })
  end
  vim.lsp.config('yamlls', { settings = { yaml = { format = { enable = false } } } })

  vim.lsp.config('powershell_es', { bundle_path = nix_info('powershellBundle') })

  vim.lsp.enable({
    'lua_ls',
    'nixd',
    'basedpyright',
    'ts_ls',
    'astro',
    'gopls',
    'rust_analyzer',
    'texlab',
    'clangd',
    'qmlls',
    'roslyn_ls',
    'cssls',
    'jsonls',
    'html',
    'tailwindcss',
    'yamlls',
    'sqls',
    'bashls',
    'powershell_es',
  })
end

return M
