-- Command-line abbreviations
vim.cmd.cabbrev('h', 'vert', 'help')
vim.cmd.cabbrev('v', 'verb')


-- :Exec {command} -- run an Ex command and show its output in a new tab,
-- e.g. :Exec highlight  or  :Exec map
vim.api.nvim_create_user_command('Exec', function(opts)
  local output = vim.api.nvim_exec2(opts.args, { output = true }).output
  vim.cmd.tabnew()
  vim.bo.buftype = 'nofile'   -- scratch buffer: closing it never asks to save
  vim.bo.bufhidden = 'wipe'
  vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(output, '\n'))
end, { nargs = '+', complete = 'command' })


-- :Snip edits the snippets of the current filetype; :Snip! edits the global ones.
-- Files live in the config directory (see completion.lua for how they are loaded).
local snippet_template = {
  '{',
  '  "Example": {',
  '    "prefix": "ex",',
  '    "body": ["first line with ${1:placeholder}", "$0"],',
  '    "description": "Shown in the completion menu"',
  '  }',
  '}',
}

vim.api.nvim_create_user_command('Snip', function(opts)
  local name = vim.bo.filetype
  if opts.bang or name == '' then
    name = 'global'
  end
  local dir = vim.fn.stdpath('config') .. '/snippets'
  local path = ('%s/%s.json'):format(dir, name)
  local is_new = vim.fn.filereadable(path) == 0

  vim.fn.mkdir(dir, 'p')
  vim.cmd.split(vim.fn.fnameescape(path))
  if is_new then
    vim.api.nvim_buf_set_lines(0, 0, -1, false, snippet_template)
  end
end, { bang = true })
