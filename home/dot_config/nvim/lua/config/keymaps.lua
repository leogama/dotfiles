-- General key mappings. Dvorak movement remaps live in dvorak.lua;
-- the leader key is set in init.lua.
local map = vim.keymap.set
local nxo = { 'n', 'x', 'o' }  -- like :noremap, minus Select mode

--[[ Lowercase key pairs unmapped by default (in Vim):
 
  B  C  D  L  M  O  P  Q  R  S  U  V  X  Y  Z
  --------------------------------------------
        cd    cm co cp cq cr cs cu cv cx cy cz
     dc       dm       dq dr ds du dv dx dy dz
  gb gc    gl                gs          gy
     vc vd    vm vo vp vq vr vs vu vv vx vy vz
     yc yd    ym yo yp yq yr ys yu yv yx    yz
                    zp zq                   zy
]]

-- Sane prefixes
map(nxo, ';', ':')

-- Never start recording into register q by accident
map(nxo, 'qq', '<Nop>')

-- Move the current line down/up. Uses :move instead of dd+p, so registers
-- (and the system clipboard, given 'clipboard') are left untouched.
map('n', '<Leader>u', '<Cmd>move .+1<CR>')
map('n', '<Leader>o', '<Cmd>move .-2<CR>')

-- Easier to reach beginning/end of line
map(nxo, '<C-a>', '^')
map('n', '<C-e>', '$')
map('x', '$', '$h')  -- do not include the line break in Visual mode

-- "next"/"last" variants use aN/iN/aL/iL, so Neovim's own Visual-mode `an`/`in`
-- (treesitter incremental selection) keep working.
require('mini.ai').setup({  -- "around, inside" movements, not AI!
    mappings = { around_next = 'aN', inside_next = 'iN', around_last = 'aL', inside_last = 'iL' },
})

-- Jump to the outermost opening bracket that is not in the first column.
-- Works like the built-in [[ and ]], which only consider a "{" in column 1.
local brace_pattern = [[{\(\n\| \)]]  -- "{" followed by a line break or a space

map('n', '[[', function()
  vim.cmd("normal! m'")
  vim.fn.search(brace_pattern, 'bW')
  vim.cmd('normal! w99[{')
end)

map('n', ']]', function()
  vim.cmd("normal! m'j0[[%")
  vim.fn.search(brace_pattern, 'W')
end)

-- Windows
map('n', '<C-w>N', '<Cmd>vnew<CR>')

-- Terminals
map('t', '<Esc><Esc>', '<C-\\><C-n>')

-- Command hotkeys
map('n', '<Leader><Space>', '<Cmd>set hlsearch! hlsearch?<CR>')  -- harmless if triggered by accident
map('n', '<Leader>/', '<Cmd>Lexplore<CR>', { silent = true })

-- Toggle the case of the word under the cursor
map('n', 'cu', 'g~iw')

-- Formatting: gw (Visual) respects comment width; gww reformats the paragraph
map('x', 'gw', ":<C-u>lua require('config.format').selection()<CR>", { silent = true })
map('n', 'gww', '{gq}gE')

-- Put each sentence of the current paragraph on its own line
map('n', '<Leader>w', function()
  vim.cmd('normal! Vip\27')  -- select the paragraph, then leave Visual mode to set '< and '>
  local first, last = vim.fn.line("'<"), vim.fn.line("'>")
  local function substitute(range, pattern, replacement, flags)
    vim.cmd(('keeppatterns silent %ss/%s/%s/%s'):format(range, pattern, replacement, flags))
  end
  if last > first then
    substitute(first .. ',' .. (last - 1), [[\n]], ' ', '')  -- join all lines into one
  end
  substitute(first, [[ \+]], ' ', 'ge')                      -- collapse repeated spaces
  substitute(first, [[\. ]], [[.\r]], 'ge')                  -- break after each sentence
end, { silent = true })


-- Edit the config: init.lua in a new tab, with the machine-local file beside it
map('n', '<Leader>rc', function()
  vim.cmd.tabedit('$MYVIMRC')
  if vim.fn.filewritable(vim.g.local_init) == 1 then
    vim.cmd.vsplit(vim.fn.fnameescape(vim.g.local_init))
    vim.cmd.wincmd('p')
  end
end, { silent = true })

-- Reload the config. `require` caches modules, so drop ours from the cache first.
map('n', '<Leader>so', function()
  for name in pairs(package.loaded) do
    if name:match('^config%.') then
      package.loaded[name] = nil
    end
  end
  vim.cmd.source('$MYVIMRC')
  vim.notify('Config reloaded')
end, { silent = true })
