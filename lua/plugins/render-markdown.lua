return {
  'MeanderingProgrammer/render-markdown.nvim',
  ft = { 'markdown', 'codecompanion', 'codecompanion_chat_input' },
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'nvim-tree/nvim-web-devicons',
  },
  config = function()
    require('render-markdown').setup {
      file_types = { 'markdown', 'codecompanion', 'codecompanion_chat_input' },
      -- Preview Markdown in normal mode and expose the source while editing.
      render_modes = { 'n', 'c', 't' },
    }
  end,
}
