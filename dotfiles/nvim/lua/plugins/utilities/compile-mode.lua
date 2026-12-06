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

      vim.filetype.add( {
         filename = {
            ["*compilation*"] = "compilation" },
      } );
   end,

   config = function()
      --- @type CompileModeOpts
      vim.g.compile_mode = {
         -- using nvim-cmp completion
         input_word_completion = true,

         -- to add ANSI escape code support (requires baleia.nvim):
         -- `baleia_options = {}` uses baleia's defaults, or pass a table to customize:
         ansi_color = { kind = "render", baleia_options = {} },

         ask_to_interrupt = false,

         buffer_name = "*compilation*",
         default_command = "",

         error_regexp_table = {
            pascal = {
               -- "main.pas(3,10) Warning: ......"
               regex = [[\(\S\+\)(\(\d\+\),\(\d\+\)) \(Warning\|Error\|Fatal\|Note\):]],
               filename = 1,
               row = 2,
               col = 3,
               type = { 4 },
            },
         },
      };
   end,
};
