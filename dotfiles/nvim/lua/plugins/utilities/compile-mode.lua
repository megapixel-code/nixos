return {
   "ej-shafran/compile-mode.nvim",
   branch = "latest",

   dependencies = {
      "nvim-lua/plenary.nvim",
      "m00qek/baleia.nvim",
   },

   init = function()
      vim.keymap.set( "n", "<leader>B", "<cmd>Compile<CR>",      { desc = "Compile" } );
      vim.keymap.set( "n", "<leader>b", "<cmd>Recompile<CR>",    { desc = "Recompile" } );
      vim.keymap.set( "n", "[e",        "<cmd>PrevError<CR>",    { desc = "Previous Error" } );
      vim.keymap.set( "n", "]e",        "<cmd>NextError<CR>",    { desc = "Next Error" } );
      vim.keymap.set( "n", "]]e",       "<cmd>CurrentError<CR>", { desc = "Current Error" } );
   end,

   config = function()
      --- @type CompileModeOpts
      vim.g.compile_mode = {
         input_word_completion = true,

         -- to add ANSI escape code support (requires baleia.nvim):
         -- `baleia_options = {}` uses baleia's defaults, or pass a table to customize:
         ansi_color = { kind = "render", baleia_options = {} },

         default_command = "",
      };
   end,
};
