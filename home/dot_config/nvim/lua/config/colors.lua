-- Colorschemes and diff-mode colors.
vim.pack.add({
  'https://github.com/antlypls/vim-colors-codeschool',
  'https://github.com/ustasb/gruvbox',
  { src = 'https://github.com/lifepillar/vim-solarized8', version = vim.version.range('*') },
})

local main_theme = 'codeschool'

-- Tweaks applied whenever codeschool is (re)loaded.
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('PatchCodeschoolGroup', { clear = true }),
  pattern = 'codeschool',
  callback = function()
    vim.cmd('highlight ColorColumn ctermbg=238')
    vim.cmd('highlight FoldColumn ctermbg=NONE guibg=NONE')
  end,
})

-- Diff mode uses its own colorscheme (and no colorcolumn).
local diff_theme = 'codeschool'

local function any_window_in_diff()
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.wo[win].diff then
      return true
    end
  end
  return false
end

local function update_diff_colors()
  -- 'colorcolumn' is window-local: hide it in diff windows, restore it afterwards.
  if vim.wo.diff then
    if vim.w.old_colorcolumn == nil then
      vim.w.old_colorcolumn = vim.wo.colorcolumn
    end
    vim.opt_local.colorcolumn = ''
  elseif vim.w.old_colorcolumn ~= nil then
    vim.opt_local.colorcolumn = vim.w.old_colorcolumn
    vim.w.old_colorcolumn = nil
  end

  -- The colorscheme is global: use the diff one while any window is in diff mode.
  if any_window_in_diff() then
    if vim.g.colors_name ~= diff_theme then
      vim.g.old_colorscheme = vim.g.colors_name or 'default'
      vim.cmd.colorscheme(diff_theme)
    end
  elseif vim.g.old_colorscheme then
    pcall(vim.cmd.colorscheme, vim.g.old_colorscheme)
    vim.g.old_colorscheme = nil
  end
end

vim.api.nvim_create_autocmd('OptionSet', {
  group = vim.api.nvim_create_augroup('DiffOptions', { clear = true }),
  pattern = 'diff',
  callback = update_diff_colors,
})

-- Main colorscheme
-- vim.g.bu_ignore_capitalization = 0  -- bug: https://github.com/ustasb/gruvbox/commit/27080f0
if not pcall(vim.cmd.colorscheme, main_theme) then
  vim.notify('Colorscheme " .. main_theme .. " not found; is the plugin installed?', vim.log.levels.WARN)
end

-- `nvim -d` may set 'diff' before this runs, in which case OptionSet never fires.
if vim.wo.diff then
  update_diff_colors()
end
