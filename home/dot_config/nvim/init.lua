vim.g.mapleader = ' '  -- must be set before mappings using <Leader>
vim.g.maplocalleader = vim.g.mapleader

-- Machine-specific settings, outside the versioned config (loaded at the end)
local config_dir = vim.fs.dirname(vim.fn.stdpath('config'))
vim.g.local_init = vim.fs.joinpath(config_dir, 'local', 'nvim-init.lua')

require('config.options')
require('config.plugins')

require('config.ai')
require('config.autocmds')
require('config.colors')
require('config.commands')
require('config.completion')
require('config.keymaps')
require('config.languages')
require('config.navigation')
require('config.tabline')
require('config.terminal')

-- Machine-specific settings: $XDG_CONFIG_HOME/local/nvim-init.lua
if vim.uv.fs_stat(vim.g.local_init) then
  local ok, err = pcall(vim.cmd.source, vim.fn.fnameescape(vim.g.local_init))
  if not ok then
    vim.notify(('Error loading %s:\n%s'):format(vim.g.local_init, err), vim.log.levels.ERROR)
  end
end
