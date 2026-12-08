-- Per-buffer 'textwidth' switching: comment lines use a narrower width than code.
-- Depends on g:textwidth_code and g:textwidth_comment (see options.lua).
local M = {}

--- Return true if the current line starts with a comment.
--- Works with both treesitter captures and regex syntax groups.
function M.in_comment()
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local first_nonblank = vim.api.nvim_get_current_line():find('%S')
  local col = first_nonblank and first_nonblank - 1 or 0

  local info = vim.inspect_pos(0, row, col, { extmarks = false, semantic_tokens = false })
  for _, items in ipairs({ info.treesitter, info.syntax }) do
    for _, item in ipairs(items) do
      local name = item.capture or item.hl_group_link or item.hl_group or ''
      if name:lower():find('comment', 1, true) then
        return true
      end
    end
  end
  return false
end

function M.widths(buf)
  return vim.b[buf].textwidth_code or vim.g.textwidth_code,
    vim.b[buf].textwidth_comment or vim.g.textwidth_comment
end

local function set_textwidth(buf, value)
  if vim.bo[buf].textwidth ~= value then
    vim.bo[buf].textwidth = value
  end
end

--- Initialize the buffer-local widths from the global defaults (once per buffer).
function M.set_defaults(buf)
  if vim.b[buf].textwidth_code == nil then
    vim.b[buf].textwidth_code = vim.g.textwidth_code
  end
  if vim.b[buf].textwidth_comment == nil then
    vim.b[buf].textwidth_comment = vim.g.textwidth_comment
  end
end

--- Adjust 'textwidth' for the current line; `event` is 'enter' or 'leave'.
function M.adjust(buf, event)
  if vim.bo[buf].textwidth == 0 then  -- feature disabled for this buffer
    return
  end
  local code, comment = M.widths(buf)
  if event == 'enter' then
    set_textwidth(buf, M.in_comment() and comment or code)
  else
    set_textwidth(buf, code)
  end
end

return M
