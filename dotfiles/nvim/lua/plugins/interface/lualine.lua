return {
   "nvim-lualine/lualine.nvim",

   opts = {
      options = {
         icons_enabled = true,
         theme = "auto",
         -- https://www.nerdfonts.com/cheat-sheet : search for "ple"
         component_separators = { left = "", right = "" },
         section_separators = { left = "", right = "" },
         disabled_filetypes = {
            statusline = { "TelescopePrompt" },
            winbar = { "TelescopePrompt" },
         },
         ignore_focus = {},
         always_divide_middle = true,
         always_show_tabline = true,
         globalstatus = false,
         refresh = {
            statusline = 1000,
            tabline = 1000,
            winbar = 1000,
            refresh_time = 16, -- ~60fps
            events = {
               "WinEnter",
               "BufEnter",
               "BufWritePost",
               "SessionLoadPost",
               "FileChangedShellPost",
               "VimResized",
               "Filetype",
               "CursorMoved",
               "CursorMovedI",
               "ModeChanged",
            },
         },
      },
      sections = {
         lualine_a = { "mode" },
         lualine_b = { "branch", "diff" },
         lualine_c = { "filename", "diagnostics" },
         lualine_x = { "encoding", "filetype" },
         lualine_y = { "progress" },
         lualine_z = { "location" },
      },
      inactive_sections = {
         lualine_a = {},
         lualine_b = {},
         lualine_c = { "filename" },
         lualine_x = { "location" },
         lualine_y = {},
         lualine_z = {},
      },
      tabline = {},
      winbar = {},
      inactive_winbar = {},
      extensions = {},

   },
};
