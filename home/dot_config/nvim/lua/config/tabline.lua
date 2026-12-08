-- Tabline: tab list on the left; optional user component, clock and date on the right.
-- Replaces the lightline tabline (the clock is useful in a full-screen terminal).
local M = {}

local function escape(text)
  return (text:gsub('%%', '%%%%'))  -- '%' is special in 'tabline'
end

local function tab_label(tabnr)
  local buffers = vim.fn.tabpagebuflist(tabnr)
  local current = buffers[vim.fn.tabpagewinnr(tabnr)]

  local modified = false
  for _, buf in ipairs(buffers) do
    if vim.bo[buf].modified then
      modified = true
      break
    end
  end

  local name = vim.fn.bufname(current)
  if vim.bo[current].buftype == 'terminal' then
    name = 'term'
  elseif name == '' then
    name = '[No Name]'
  else
    name = vim.fn.fnamemodify(name, ':t')
  end
  return ('%d %s%s'):format(tabnr, escape(name), modified and ' +' or '')
end

function M.render()
  local parts = {}
  local current_tab = vim.fn.tabpagenr()
  for tabnr = 1, vim.fn.tabpagenr('$') do
    local highlight = tabnr == current_tab and 'TabLineSel' or 'TabLine'
    -- %{n}T makes the label clickable
    parts[#parts + 1] = ('%%#%s#%%%dT %s '):format(highlight, tabnr, tab_label(tabnr))
  end
  parts[#parts + 1] = '%#TabLineFill#%T%='  -- fill the gap and right-align what follows

  local right = {}
  local user = vim.g.tabline_user_component  -- e.g. a status icon set by other config/plugins
  if user and user ~= '' then
    right[#right + 1] = escape(user)
  end
  right[#right + 1] = vim.fn.strftime('%H:%M')
  right[#right + 1] = vim.fn.strftime('%a %d %b')
  parts[#parts + 1] = '%#TabLine# ' .. table.concat(right, ' │ ') .. ' '

  return table.concat(parts)
end

vim.o.tabline = "%!v:lua.require'config.tabline'.render()"

-- Redraw the tabline right after each minute change, so the clock is never late
-- (and stays right after suspend/resume, since every tick re-reads the time).
local function schedule_next_tick()
  local delay_ms = (60 - tonumber(os.date('%S'))) * 1000 + 100
  vim.g.tabline_clock_timer = vim.fn.timer_start(delay_ms, function()
    vim.cmd.redrawtabline()
    schedule_next_tick()
  end)
end

if vim.g.tabline_clock_timer then  -- config reloaded: do not stack timers
  vim.fn.timer_stop(vim.g.tabline_clock_timer)
end
schedule_next_tick()

return M
