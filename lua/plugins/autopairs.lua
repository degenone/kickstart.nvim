-- autopairs
-- https://github.com/windwp/nvim-autopairs

return {
  'windwp/nvim-autopairs',
  -- Initialize after the UI appears so this does not add first-insert latency.
  event = 'VimEnter',
  config = function()
    require('nvim-autopairs').setup {}
  end,
}
