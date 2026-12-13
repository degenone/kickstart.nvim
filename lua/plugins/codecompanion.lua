local code_assistant_dir = vim.env.NVIM_CODE_ASSISTANT_DIR
local code_assistant_enabled = code_assistant_dir ~= nil and code_assistant_dir ~= '' and vim.uv.fs_stat(code_assistant_dir) ~= nil

return {
  'olimorris/codecompanion.nvim',
  enabled = not code_assistant_enabled,
  cmd = {
    'CodeCompanion',
    'CodeCompanionChat',
    'CodeCompanionActions',
    'CodeCompanionCmd',
  },
  keys = {
    { '<leader>ac', '<cmd>CodeCompanionChat Toggle<cr>', mode = { 'n', 'v' }, desc = 'Toggle AI Chat' },
    { '<leader>aa', '<cmd>CodeCompanionChat Add<cr>', mode = 'v', desc = 'Add Selection to Chat' },
    { '<leader>ap', '<cmd>CodeCompanionActions<cr>', mode = { 'n', 'v' }, desc = 'AI Action Palette' },
  },
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-treesitter/nvim-treesitter',
    'MeanderingProgrammer/render-markdown.nvim',
    'Davidyz/VectorCode',
  },
  config = function()
    local model_num_ctx = {
      ['gemma4:26b'] = 24576,
      ['qwen3:14b'] = 32768,
      ['devstral:24b'] = 24576,
    }

    local function selected_model(adapter)
      if type(adapter) ~= 'table' then return 'gemma4:26b' end
      if type(adapter.model) == 'table' and adapter.model.name then return adapter.model.name end
      if type(adapter.schema) == 'table' and type(adapter.schema.model) == 'table' then
        return adapter.schema.model.default
      end
      return 'gemma4:26b'
    end

    require('vectorcode').setup {
      async_backend = 'default',
    }
    require('codecompanion').setup {
      extensions = {
        vectorcode = {
          opts = {
            add_tool = true,
          },
        },
      },
      interactions = {
        chat = {
          adapter = 'local',
          tools = {
            insert_edit_into_file = {
              opts = {
                require_approval_before = {
                  buffer = true,
                  file = true,
                },
              },
            },
            create_file = {
              opts = {
                require_approval_before = true,
              },
            },
            opts = {
              default_tools = {
                'grep_search',
                'file_search',
                'read_file',
                'vectorcode_toolbox',
                'get_diagnostics',
                'get_changed_files',
                'fetch_webpage',
                'web_search',
              },
            },
          },
        },
        inline = {
          adapter = 'local',
        },
      },
      adapters = {
        http = {
          ['local'] = function()
            return require('codecompanion.adapters').extend('ollama', {
              name = 'local',
              formatted_name = 'Local',
              schema = {
                model = {
                  default = 'gemma4:26b',
                },
                num_ctx = {
                  default = function(self)
                    return model_num_ctx[selected_model(self)] or 24576
                  end,
                },
              },
            })
          end,
        },
      },
    }

    -- VectorCode registers tools using CodeCompanion's v18 `callback` table,
    -- 4-arg `cmds(self, args, input, cb)`, and `output.success/error(self, tools, cmd, data)`.
    -- v19 expects those fields at the top level and passes `(self, args, opts)` / `(self, data, meta)`.
    local tools = require('codecompanion.config').interactions.chat.tools
    for _, tool in pairs(tools) do
      if type(tool) == 'table' and type(tool.callback) == 'table' and not tool.schema then
        for k, v in pairs(tool.callback) do
          if tool[k] == nil then tool[k] = v end
        end
        if type(tool.cmds) == 'table' then
          for i, cmd in ipairs(tool.cmds) do
            if type(cmd) == 'function' then
              tool.cmds[i] = function(self, args, opts)
                local input = type(opts) == 'table' and opts.input or opts
                local cb = type(opts) == 'table' and opts.output_cb or nil
                return cmd(self, args, input, cb)
              end
            end
          end
        end
        if type(tool.output) == 'table' then
          for _, key in ipairs { 'success', 'error' } do
            local fn = tool.output[key]
            if type(fn) == 'function' then
              tool.output[key] = function(self, data, meta)
                local tools_obj = type(meta) == 'table' and meta.tools or meta
                local cmd = type(meta) == 'table' and (meta.cmd or self.args) or self.args
                return fn(self, tools_obj, cmd, data)
              end
            end
          end
        end
      end
    end
  end,
}
