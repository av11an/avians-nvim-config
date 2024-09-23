---@type LazySpec[]
return {
  -- check README: https://code.amazon.com/packages/Vim-code-browse
  {
    url = 'ssh://ellisevh@git.amazon.com:2222/pkg/Vim-code-browse.git',
    branch = 'mainline',
    dependencies = 'tpope/vim-fugitive',
    event = 'VeryLazy',
  },
  {
    -- https://w.amazon.com/bin/view/VimIon
    url = 'ssh://ellisevh@git.amazon.com:2222/pkg/VimIon.git',
    branch = 'master',
  },
  {
    -- https://w.amazon.com/bin/view/Barium/
    url = 'ssh://ellisevh@git.amazon.com/pkg/NinjaHooks.git',
    branch = 'mainline',
    config = function(self)
      local brazil_config = self.dir .. '/configuration/vim/amazon/brazil-config'
      vim.opt.runtimepath:append(brazil_config)
      -- Make my own filetype thing to override neovim applying ".conf" file type.
      -- You may or may not need this depending on your setup.
      vim.filetype.add {
        filename = {
          ['Config'] = function()
            vim.b.brazil_package_Config = 1
            return 'brazil-config'
          end,
        },
      }
    end,
  },
  {
    'neovim/nvim-lspconfig',
    opts = function(_, opts)
      local lspconfig = require 'lspconfig'
      local configs = require 'lspconfig.configs'

      -- Check if the config is already defined (useful when reloading this file)
      if not configs.barium then
        configs.barium = {
          default_config = {
            cmd = { 'barium' },
            filetypes = { 'brazil-config' },
            root_dir = function(fname)
              return lspconfig.util.find_git_ancestor(fname)
            end,
            settings = {},
          },
        }
      end
      lspconfig.barium.setup {}

      return opts
    end,
  },
}
