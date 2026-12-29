-- LSP and diagnostics. Replaces ALE + vim-lsp + vim-lsp-settings + vim-lsp-ale.
-- Server definitions (cmd, filetypes, root markers) come from nvim-lspconfig.
-- Parsers are managed by the nvim-treesitter plugin: brew install tree-sitter-cli

-- Servers to use. Only the ones found in $PATH are enabled, so a missing server
-- never produces errors (same idea as the `if executable(...)` guards of the old vimrc).
local servers = {       -- npm install -g tree-sitter-cli
  'bashls',             -- npm install -g bash-language-server
  'lua_ls',             -- bin/brew install lua-language-server
  'pyright',            -- npm install -g pyright | :TSInstall python  (brew install tree-sitter-python?)
  'r_language_server',  -- Rscript -e 'install.packages("languageserver")' # R.nvim plugin; may need r-cran-fs
  'texlab',             -- bin/brew install texlab
}

for _, name in ipairs(servers) do
  local cmd = vim.lsp.config[name].cmd
  if type(cmd) == 'table' and vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.diagnostic.config({
  virtual_text = { current_line = true },  -- message at the end of the current line only
  severity_sort = true,
  float = { source = true },
})

-- Show complete message in pop-up, for when a long message is truncated
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show line diagnostic' })

-- Toggle diagnostics in the current buffer
vim.keymap.set('n', '<Leader>a', function()
  local bufnr = vim.api.nvim_get_current_buf()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
end)

-- Neovim already starts tree-sitter highlighting for lua, markdown, help and query.
-- The other filetypes keep the regex syntax unless they are started here. The parsers for
-- 'c' and 'vim' ship with Neovim, so adding them to the pattern needs no installation.
-- R.nvim needs tree-sitter for various features.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('TreesitterStart', { clear = true }),
  pattern = { 'r', 'python' },  -- e.g. { 'r', 'c', 'vim' }
  callback = function(args)
    vim.treesitter.start(args.buf)  -- NOT silently skipped while the parser is missing (no pcall)
  end,
})


--- R ---

-- Disable R.nvim insert-mode mapping.
require('r').setup({
  disable_cmds = { 'RInsertLineOutput', 'RInsertPipe', 'RUndebug' },
  esc_term = false,  -- use custom <Esc><Esc> mapping
})


--- Lua ---

local config_dir = vim.fn.stdpath('config')

-- Plugins (by vim.pack name) whose code should be visible to lua_ls
local library_plugins = { 'mini.snippets' }
local nvim_globals = { 'vim', 'MiniSnippets'}

-- Start a dedicated client rooted at the config dir for files inside it
vim.lsp.config('lua_ls', {

  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    if vim.startswith(name, config_dir .. '/') then
      on_dir(config_dir)
      return
    end
    local root = vim.fs.root(bufnr, { '.luarc.json', '.git' })
    if root then
      on_dir(root)
    end
  end,

  on_init = function(client)
    if client.root_dir ~= config_dir then
      return
    end
    local library = { vim.env.VIMRUNTIME }
    for _, plugin in ipairs(vim.pack.get()) do
      if vim.tbl_contains(library_plugins, plugin.spec.name) then
        table.insert(library, plugin.path)  --FIXME: not working (ex.: MiniSnippet)
      end
    end
    -- Make lua_ls aware of the Neovim runtime and the `vim` global
    client.settings = vim.tbl_deep_extend('force', client.settings or {}, {
      Lua = {
        runtime = { version = 'LuaJIT' },
        diagnostics = { globals = nvim_globals },
        workspace = { checkThirdParty = false, library = library },
      },
    })
    client:notify('workspace/didChangeConfiguration', { settings = client.settings })
  end,
})
