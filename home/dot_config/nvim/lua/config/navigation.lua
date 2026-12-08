-- movements in Dvorak home row: h ← | u ↓ | o ↑ | s →
local map = vim.keymap.set
local nxo = { 'n', 'x', 'o' }  -- like :noremap, but excluding Select

-- undo/redo go from u/<C-r> to j/k; `l` is free (for new remapping!)
map(nxo, 'l', '<Nop>')
map(nxo, 'j', 'u')
map(nxo, 'k', '<C-r>')

-- movimento (gj/gk: por linha de tela quando 'wrap' estiver ligado)
map(nxo, 's', 'l')  -- `h` stays native
map({'n', 'x'}, 'o', 'gk')
map({'n', 'x'}, 'u', 'gj')
map('o', 'o', function()
  if vim.v.operator == 'd' and vim.wo.diff then
    return 'o'
  end
  return 'k'
end, { expr = true })
map('o', 'u', 'j')

-- insert: arrows in the home row
map('i', '<C-h>', '<Left>')
map('i', '<C-s>', '<Right>')
map('s', '<C-h>', '<Nop>')  -- don't break snippet expansion

-- Moving (among) windows
local dirs = { h = 'h', s = 'l', o = 'k', u = 'j' }  -- key → direction
for key, dir in pairs(dirs) do
  -- Navigation: see complement below
  if key == 'o' or key == 'u' then
    map(nxo, '<C-w>' .. key, '<C-w>' .. dir)
    map(nxo, '<C-w><C-' .. key .. '>', '<C-w>' .. dir)
  end
  -- <C-w> + UPPERCASE move window
  map(nxo, '<C-w>' .. key:upper(), '<C-w>' .. dir:upper())
end

-- Is the window side by side with any other window? (any 'row' ancestor)
local function has_horizontal_neighbors(win)  -- by Claude
  local function find(node, inside_row)
    local kind, body = node[1], node[2]
    if kind == 'leaf' then
      if body == win then
        return inside_row
      end
      return nil
    end
    for _, child in ipairs(body) do
      local found = find(child, inside_row or kind == 'row')
      if found ~= nil then
        return found
      end
    end
    return nil
  end
  return find(vim.fn.winlayout(), false) == true
end

-- Left/right when the window has horizontal neighbors, up/down otherwise
local function navigate(horizontal, vertical)
  return function()
    local win = vim.api.nvim_get_current_win()
    local dir = has_horizontal_neighbors(win) and horizontal or vertical
    vim.cmd.wincmd({ dir, count = vim.v.count1 })
  end
end

map({ 'n', 't' }, '<C-h>', navigate('h', 'k'), { desc = 'Window left (up if no side-by-side windows)' })
map({ 'n', 't' }, '<C-s>', navigate('l', 'j'), { desc = 'Window right (down if no side-by-side windows)' })

-- <Enter> opens a line below, except where it has its own job:
-- non-modifiable buffers (quickfix, help, plugin windows) and the cmdline window.
map({ 'x', 'o' }, '<CR>', 'o')  -- needed at all?
map('n', '<CR>', function()
  if vim.bo.modifiable and not vim.bo.readonly and vim.fn.getcmdwintype() == '' then
    return 'o'
  end
  return '<CR>'
end, { expr = true })

-- Navigate tags
map('n', '<C-Left>', '<C-t>')  -- alternative
map('n', '<C-Right>', function()
  local ok, msg = pcall(vim.cmd.tag)
  if not ok then
    vim.notify(msg, vim.log.levels.WARN)
  end
end)
