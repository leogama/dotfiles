-- REPL terminal, one per tab (kept in the tab variable t:repl_buf).
local function repl_channel()
  local buf = vim.t.repl_buf
  if buf and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == 'terminal' then
    local chan = vim.bo[buf].channel
    if chan ~= 0 then
      return chan
    end
  end
  vim.notify('No REPL in this tab (use :Term {cmd})', vim.log.levels.WARN)
end

-- Create the REPL terminal in a split, close it when the process exits,
-- and stay in the current window.
vim.api.nvim_create_user_command('Term', function(opts)
  vim.cmd.new()
  local buf = vim.api.nvim_get_current_buf()
  vim.b[buf].repl = true  -- keeps the TermOpen autocmd from entering Terminal mode
  vim.fn.jobstart(opts.args, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          pcall(vim.api.nvim_buf_delete, buf, { force = true })
        end
      end)
    end,
  })
  vim.t.repl_buf = buf
  vim.cmd.wincmd('p')
end, { nargs = 1, complete = 'shellcmd' })

-- Send the current line to the REPL and move to the next one.
vim.keymap.set('n', '<Leader>d', function()
  local chan = repl_channel()
  if chan then
    vim.fn.chansend(chan, vim.api.nvim_get_current_line() .. '\r')
    vim.cmd('normal! j^')  -- `!`: native j (down), not the Dvorak undo
  end
end, { silent = true, desc = 'Send line to REPL' })

-- Clear the REPL screen (Ctrl-L).
vim.keymap.set('n', '<Leader>l', function()
  local chan = repl_channel()
  if chan then
    vim.fn.chansend(chan, vim.keycode('<C-l>'))
  end
end, { silent = true, desc = 'Clear REPL screen' })
