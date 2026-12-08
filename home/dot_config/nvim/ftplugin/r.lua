local function bufmap(modes, lhs, rhs)
  vim.keymap.set(modes, lhs, rhs, { buf = 0 } )
end

bufmap('i', "..", "|>")
bufmap('i', "...", "...")
bufmap('ia', "--", "<-")
bufmap('ia', "inn", "%in%")
