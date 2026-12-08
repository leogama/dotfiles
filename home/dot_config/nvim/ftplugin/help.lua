-- after/ftplugin/help.lua
vim.opt_local.colorcolumn = ''
vim.opt_local.cursorline = false
vim.opt_local.list = false

-- <nowait> so that 2-character mappings (e.g. ds from Surround) do not delay `d`.
local function map(lhs, rhs)
  vim.keymap.set('n', lhs, rhs, { buffer = true, nowait = true, silent = true })
end
map('d', '<C-d>')
map('u', '<C-u>')
map('<Space>', '<C-f>')
map('<S-Space>', '<C-b>')
map('q', '<Cmd>quit<CR>')

-- Keep the help text centered: a blank 'statuscolumn' acts as the left margin.
local TEXT_WIDTH = 78

local function set_margin(win)
  local margin = math.max(math.floor((vim.api.nvim_win_get_width(win) - TEXT_WIDTH) / 2), 0)
  vim.api.nvim_set_option_value(
    'statuscolumn',
    '%#Normal#' .. string.rep(' ', margin),
    { scope = 'local', win = win }
  )
end

local function update_help_windows(wins)
  for _, win in ipairs(wins) do
    if vim.api.nvim_win_is_valid(win)
        and vim.bo[vim.api.nvim_win_get_buf(win)].filetype == 'help' then
      set_margin(win)
    end
  end
end

-- One group for all help buffers: recreated (not accumulated) on each load.
local group = vim.api.nvim_create_augroup('HelpMargin', { clear = true })
vim.api.nvim_create_autocmd('WinResized', {
  group = group,
  callback = function() update_help_windows(vim.v.event.windows) end,
})
vim.api.nvim_create_autocmd('BufWinEnter', {
  group = group,
  callback = function() update_help_windows({ vim.api.nvim_get_current_win() }) end,
})

set_margin(0)  -- current window, right away
