local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Narrower textwidth on comment lines while typing.
local textwidth = require('config.textwidth')
local tw_group = augroup('CommentTextwidth', { clear = true })

autocmd('BufEnter', {
  group = tw_group,
  callback = function(args) textwidth.set_defaults(args.buf) end,
})
autocmd({ 'InsertEnter', 'CursorMovedI' }, {
  group = tw_group,
  callback = function(args) textwidth.adjust(args.buf, 'enter') end,
})
autocmd('InsertLeave', {
  group = tw_group,
  callback = function(args) textwidth.adjust(args.buf, 'leave') end,
})


-- Terminal buffer behave more like Vim.
local group = augroup('TerminalStartInsert', { clear = true })

-- New terminal: go straight to Terminal mode
vim.api.nvim_create_autocmd('TermOpen', {
  group = group,
  callback = function() vim.cmd.startinsert() end,
})

-- Coming back to an existing terminal buffer (window switch, :buffer, ...)
vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
  group = group,
  pattern = 'term://*',
  callback = function() vim.cmd.startinsert() end,
})


-- Update the "Updated:  14-11-2026
local function update_timestamp(buf)
  if not vim.bo[buf].modifiable then
    return
  end
  local prefix = 'Updated:  '  -- note the two trailing spaces
  local today = os.date('%d-%m-%Y')
  local lines = vim.api.nvim_buf_get_lines(buf, 0, 100, false)
  for lnum, line in ipairs(lines) do
    local _, prefix_end = line:find(prefix, 1, true)
    if prefix_end then
      if line:sub(prefix_end + 1) ~= today then
        vim.api.nvim_buf_set_text(buf, lnum - 1, prefix_end, lnum - 1, #line, { today })
      end
      return
    end
  end
end

autocmd('BufWritePre', {
  group = augroup('TimeStamping', { clear = true }),
  callback = function(args) update_timestamp(args.buf) end,
})
