-- Plugins managed by vim.pack
-- Plugin options must be set before the plugins are loaded.

local gh = function(repo)
    return 'https://github.com/' .. repo
end

vim.pack.add({
    gh('chrisbra/Recover.vim'),

    -- Quotes, brackets and tags
    gh('tpope/vim-surround'),
    -- FIXME: vim-repeat remaps 'u' when loaded (after init.lua)
    --gh('tpope/vim-repeat'),  -- makes `.` repeat surround commands
    gh('kana/vim-textobj-user'),
    gh('beloglazov/vim-textobj-quotes'),
    gh('Julian/vim-textobj-brace'),
    gh('AshinGau/HTML-AutoCloseTag'),
    gh('nvim-mini/mini.ai'),  -- extra text objects (argument, any bracket, etc.)

    -- Focus mode
    gh('subnut/vim-iawriter'),
    gh('junegunn/goyo.vim'),
    gh('junegunn/limelight.vim'),
    gh('reedes/vim-colors-pencil'),

    -- AI tools
    gh('milanglacier/minuet-ai.nvim'),       -- inline LLM suggestions using curl

    -- Language-specific support: LSP, parser, syntax, completion, etc.
    gh('neovim/nvim-lspconfig'),            -- defines servers
    gh('nvim-treesitter/nvim-treesitter'),  -- manages treesitter parsers
    gh('nvim-mini/mini.snippets'),          -- snippet loader/matcher (vim.snippet)
    gh('rafamadriz/friendly-snippets'),     -- replaces vim-snippets
    gh('R-nvim/R.nvim'),
    --{ gh('snakemake/snakemake'), subdir = 'misc/vim' },  -- not implemented
})

-- AutoClose is not listed below: a patched copy lives in plugin/AutoClose.vim.
vim.g.AutoCloseExpandSpace = 0  -- do not expand <Space> after an opening char into "( | )"
vim.g.AutoClosePumvisible = { ESC = '' }  -- with the completion menu always open, <Esc> must still leave Insert mode

vim.g.goyo_width = 80
vim.g.goyo_decoration_elements = { '~' }
vim.g.goyo_decoration_density = 0.03  -- just a hint of texture
