-- Completion (built-in) and snippets (vim.snippet, with mini.snippets as the loader).
-- Replaces SuperTab + UltiSnips + vim-snippets.

local MAX_ABBR = 25
local MAX_MENU = 35
local MAX_HEIGHT = 15

-- Completion menu while typing. Sources, in order: LSP (through 'omnifunc'),
-- current buffer, other windows, other loaded buffers.
vim.o.autocomplete = true
vim.o.complete = 'o,.,w,b'
vim.o.completeopt = 'menu,menuone,noselect,popup'
vim.o.pumheight = MAX_HEIGHT  -- pum == pop-up menu

-- Limit the menu width by truncating long snippet descriptions.
-- Alternative: vim.o.pummaxwidth = 75
local function truncate(text, max)
  if vim.fn.strchars(text) <= max then
    return text
  end
  return vim.fn.strcharpart(text, 0, max - 1) .. '…'
end

-- Limit completion menu pop-up dimensions by truncating long fields.
local settings = {
  convert = function(item)
    return {
      abbr = truncate(item.label, MAX_ABBR),
      menu = truncate(item.detail or '', MAX_MENU),
    }
  end,
}

-- Make the LSP clients (including the snippet server) feed the completion menu.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('LspCompletion', { clear = true }),
  callback = function(args)

    -- Hack to disable completion auto-trigger after whitespace.
    -- NOTE: It's primarily for Lua, but also applies to every other LSP.
    -- FIXME: Neovim simply ignores the provider's trigger characters.
    --local client = vim.lsp.get_client_by_id(args.data.client_id)
    --local provider = client and client.server_capabilities.completionProvider
    --if provider and provider.triggerCharacters then
    --  provider.triggerCharacters = vim.tbl_filter(function(c)
    --    return c ~= ' '
    --  end, provider.triggerCharacters)
    --end

    vim.lsp.completion.enable(true, args.data.client_id, args.buf, settings)
  end,
})


local map = vim.keymap.set

-- <Tab>/<S-Tab> move through the menu; <C-y> accepts, <C-e> cancels.
--map('i', '<Tab>', function()
--  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
--end, { expr = true })

--map('i', '<S-Tab>', function()
--  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
--end, { expr = true })


-- Snippets: LSP-format files are loaded by mini.snippets; vim.snippet expands them.
local gen_loader = require('mini.snippets').gen_loader
require('mini.snippets').setup({
  snippets = {
    gen_loader.from_file(vim.fn.stdpath('config') .. '/snippets/global.json'),  -- own, any filetype
    gen_loader.from_lang(),  -- snippets/<filetype>.json from the runtimepath (own + friendly-snippets)
  },
  expand = {
    insert = function(snippet) vim.snippet.expand(snippet.body) end,
  },
})
MiniSnippets.start_lsp_server()  -- also lists the snippets in the completion menu

-- Jump through the tabstops, as with UltiSnips (falls back to the old behaviour otherwise).
map({'i', 's'}, '<C-u>', function()
  if vim.snippet.active({ direction = 1 }) then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  else
    return '<C-u>'
  end
end, { expr = true })

map({'i', 's'}, '<C-o>', function()
  if vim.snippet.active({ direction = -1 }) then
    return '<Cmd>lua vim.snippet.jump(-1)<CR>'
  else
    return '<C-o>'
  end
end, { expr = true })

-- List all snippets available here and pick one (was UltiSnipsListSnippets, <C-t>).
map('i', '<C-t>', function()
  MiniSnippets.expand({ match = false })
end)

-- The loaders cache the snippet files: re-read them after saving one of ours.
vim.api.nvim_create_autocmd('BufWritePost', {
  group = vim.api.nvim_create_augroup('ReloadSnippets', { clear = true }),
  pattern = vim.fn.stdpath('config') .. '/snippets/*.json',
  callback = function() require('mini.snippets').setup(MiniSnippets.config) end,
})
