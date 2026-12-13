-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

return {
  'nvim-neo-tree/neo-tree.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-mini/mini.nvim', -- provides mocked nvim-web-devicons via mini.icons
    'MunifTanjim/nui.nvim',
  },
  -- Load before startup directory buffers so Neo-tree can replace Netrw.
  lazy = false,
  cmd = 'Neotree',
  keys = {
    {
      '\\',
      function()
        if vim.bo.filetype == 'neo-tree' then
          vim.cmd 'Neotree close'
        else
          vim.cmd 'Neotree focus'
        end
      end,
      desc = 'NeoTree focus or close',
    },
  },
  opts = {
    filesystem = {
      -- Keep the directory tree in Neo-tree's normal sidebar position.
      hijack_netrw_behavior = 'open_default',
      window = {
        mappings = {
          ['\\'] = 'close_window',
        },
      },
    },
  },
}
