-- AI code completion with minuet-ai.nvim, invoked manually and shown as
-- virtual text. One OpenRouter key serves both presets; it is read from
-- $OPENROUTER_API_KEY.

local openrouter = 'https://openrouter.ai/api/v1'

require('minuet').setup({
  --auto_trigger_ft = {},  -- autotriggering off (default)
  enabled_ft = { 'bash', 'lua', 'python', 'r', 'sh', 'zsh' },
  notify = 'warn',  -- use 'debug' while troubleshooting
  request_timeout = 3,

  virtualtext = {
    auto_trigger_ft = {},  -- manual only
    keymap = {
      --next = '<M-n>',  -- request a suggestion, or cycle to the next one
      --prev = '<M-p>',  -- same, backwards
      accept = '<M-y>',
      accept_line = '<M-l>',
      dismiss = '<M-e>',
    },
  },

  provider = 'openai_compatible',  -- chat model (Claude Haiku) by default
  provider_options = {
    openai_compatible = {
      api_key = 'OPENROUTER_API_KEY',  -- the *name* of the environment variable, not the key itself
      end_point = openrouter .. '/chat/completions',
      model = 'anthropic/claude-haiku-5.5',
      name = 'OpenRouter',
      optional = {
        max_tokens = 128,
        reasoning = { effort = 'none' },  -- no thinking: lower latency and cost ('minimal' if rejected)
      },
    },
  },

  -- Switch with :Minuet change_preset <name>.
  presets = {
    haiku = {
      provider = 'openai_compatible',
      n_completions = 3,  -- presets are merged cumulatively, so revert the FIM's value
    },
    qwen = {  -- FIM with Qwen's special tokens written by hand (no `suffix` field)
      provider = 'openai_fim_compatible',
      n_completions = 1,  -- for FIM models this is the number of requests per trigger
      provider_options = {
        openai_fim_compatible = {
          api_key = 'OPENROUTER_API_KEY',
          name = 'OpenRouter',
          end_point = openrouter .. '/completions',
          model = 'qwen/qwen3-coder-next',
          optional = {
            max_tokens = 64,
            -- The model tends to keep writing past the middle: stop at the first blank line.
            stop = { '\n\n', '<|endoftext|>', '<|file_sep|>' },
          },
          template = {
            prompt = function(before, after, _)
              return '<|fim_prefix|>' .. before .. '<|fim_suffix|>' .. after .. '<|fim_middle|>'
            end,
            suffix = false,
          },
        },
      },
    },
  },
})


-- Request a suggestion, or cycle to the next/previous one. Minuet hides
-- its ghost text while a completion menu is visible, so close the menu
-- first and then run the Minuet action.

local function minuet_action(name)
  return function()
    local close = vim.fn.pumvisible() == 1 and '<C-e>' or ''
    return close .. ('<Cmd>lua require("minuet.virtualtext").action.%s()<CR>'):format(name)
  end
end

vim.keymap.set('i', '<M-n>', minuet_action('next'), {
  expr = true, silent = true, desc = 'AI suggestion: request / next'
})
vim.keymap.set('i', '<M-p>', minuet_action('prev'), {
  expr = true, silent = true, desc = 'AI suggestion: request / previous'
})


-- Toggle between the chat model (haiku) and the FIM model (qwen).

local presets = { 'haiku', 'qwen' }
local current = 1

vim.keymap.set({ 'i', 'n' }, '<M-t>', function()
  require('minuet.virtualtext').action.dismiss()
  current = current % #presets + 1
  vim.cmd('Minuet change_preset ' .. presets[current])
end, { desc = 'Toggle AI model (haiku / qwen)' })
