-- Selection formatting that is aware of comment lines.
local textwidth = require('config.textwidth')
local M = {}

--- Format the last Visual selection, using the comment width when its
--- first line is a comment and the code width otherwise.
function M.selection()
  local first = vim.fn.line("'<")
  local saved_cursor = vim.api.nvim_win_get_cursor(0)

  vim.api.nvim_win_set_cursor(0, { first, 0 })
  local code, comment = textwidth.widths(0)
  local width = textwidth.in_comment() and comment or code
  vim.api.nvim_win_set_cursor(0, saved_cursor)

  vim.bo.textwidth = width
  vim.cmd('normal! gvgw')
  vim.bo.textwidth = code
end

return M
