-- Global options.
local o, g = vim.o, vim.g  -- g == gui?

-- Appearance
o.termguicolors = true      -- Neovim supposedly autodetects; was: "sil! set termguicolors"
o.background = 'dark'
o.cursorline = true
o.cursorlineopt = 'line'    -- do not highlight line number
o.laststatus = 3            -- global status line
o.list = true
vim.opt.listchars = { precedes = '«', extends = '»', tab = '>―' }
o.number = true
o.relativenumber = true
o.showmatch = true          -- highlight matching brackets
o.showtabline = 2           -- tab bar always visible
--o.showmode = false        -- only when statusline displays mode

-- Indentation
o.expandtab = true
o.shiftround = true         -- round the indent to a multiple of 'shiftwidth'
o.shiftwidth = 0            -- follow 'tabstop'
o.softtabstop = -1          -- follow 'shiftwidth'
o.tabstop = 4

-- Text wrapping and formatting
g.textwidth_code = 80       -- used by autocommands
g.textwidth_comment = 72
o.textwidth = g.textwidth_code
o.colorcolumn = '+2'        -- highlight second column after 'textwidth'
o.linebreak = true          -- break line at spaces when wrap is set
o.wrap = false
vim.opt.formatoptions:append({ r = true, l = true })  -- 'j' já é padrão

-- Clipboard
vim.opt.clipboard = { 'unnamed', 'unnamedplus' }

-- Miscelaneous
o.autowrite = true          -- automatically save before commands like :next and :make
o.hlsearch = false          -- use mapping to toggle search "highlight all"
o.ignorecase = true
o.smartcase = true          -- becomes case-sensitive with uppercase characters
o.modeline = true
o.modelines = 2             -- number of lines to look at begin/end of file
o.modelineexpr = true       -- allow modeline expressions (ex.: for defining custom folding)
o.scrolloff = 1             -- minimum number of lines to show before/after the cursor line
o.sessionoptions = 'blank,folds,tabpages'  -- TODO: test effects of the :mksession command
o.sidescroll = 30           -- how many characters should the terminal be scrolled horizontally
o.splitbelow = true
o.splitright = true
o.ttimeoutlen = 10          -- NOTE: if arrows, Alt or escape sequences fail, try 50 for example
vim.opt.viewoptions:remove('options')  -- do't save buffer options, mappings, etc. with :mkview
o.virtualedit = 'block'     -- allow selection beyond end of the line in Visual block mode
o.visualbell = true
o.belloff = ''  -- all events, like Vim; to silence some, list them: 'backspace,cursor,complete'

-- Search upwards and downwards in a directory tree using "*", "**" and ";".
-- See 'file-searching' for info and syntax.
vim.opt.path:append('**')

-- Default filetypes
g.asmsyntax = 'nasm'
g.tex_flavor = 'latex'
