-- :h lspconfig-all

return {
   {
      "neovim/nvim-lspconfig",
      dependencies = {
         "hrsh7th/cmp-nvim-lsp",
         "L3MON4D3/LuaSnip",
      },

      config = function()
         local capabilities = require( "cmp_nvim_lsp" ).default_capabilities();

         capabilities.textDocument.foldingRange = {
            -- for folding plugin
            dynamicRegistration = false,
            lineFoldingOnly = true,
         };

         M = {
            { -- Lua
               name = "lua_ls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Python
               name = "pyrefly",
               args = {
                  capabilities = capabilities,
                  settings = {
                     python = {
                        pyrefly = {
                           displayTypeErrors = "force-on",
                        },
                     },
                  },
               },
            },
            { -- C, Cpp, ...
               name = "clangd",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Bash, Zsh
               name = "bashls",
               args = {
                  capabilities = capabilities,
                  filetypes = { "bash", "sh", "zsh" },
               },
            },
            { -- Json, Jsonc
               name = "jsonls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- yaml
               name = "yamlls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- CSS
               name = "cssls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Html
               name = "superhtml",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Typst
               name = "tinymist",
               args = {
                  capabilities = capabilities,
                  settings = {
                     formatterMode = "typstyle",
                     exportPdf = "onType",
                     outputPath = vim.fn.stdpath( "cache" ) .. "lsp/typst_preview",
                  },
               },
            },
            { -- Nix
               name = "nil_ls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Nix
               name = "nixd",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- Scala
               name = "metals",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- QML
               name = "qmlls",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- cmake
               name = "neocmake",
               args = {
                  capabilities = capabilities,
               },
            },
            { -- toml
               name = "tombi",
               args = {
                  capabilities = capabilities,
               },
            },
         };

         for _, server in ipairs( M ) do
            vim.lsp.config( server.name, server.args );
            vim.lsp.enable( server.name );
         end;
      end,
   },
};
