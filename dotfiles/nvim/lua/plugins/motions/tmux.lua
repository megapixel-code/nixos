return {
   "smart-splits-nvim/smart-splits.nvim",

   init = function()
      -- moving between splits
      vim.keymap.set( "n", "<M-h>", require( "smart-splits" ).move_cursor_left );
      vim.keymap.set( "n", "<M-k>", require( "smart-splits" ).move_cursor_up );
      vim.keymap.set( "n", "<M-j>", require( "smart-splits" ).move_cursor_down );
      vim.keymap.set( "n", "<M-l>", require( "smart-splits" ).move_cursor_right );

      vim.keymap.set( "n", "<M-H>", require( "smart-splits" ).swap_buf_left );
      vim.keymap.set( "n", "<M-J>", require( "smart-splits" ).swap_buf_down );
      vim.keymap.set( "n", "<M-K>", require( "smart-splits" ).swap_buf_up );
      vim.keymap.set( "n", "<M-L>", require( "smart-splits" ).swap_buf_right );

      vim.keymap.set( "n", "<M-Q>", "<cmd>quit<CR>" );
   end,
   dependencies = {
      { "smart-splits-nvim/backend-tmux", main = "smart-splits-backend-tmux" },
   },
   opts = {
      mux = { backend = "smart-splits-backend-tmux" },
      swap = {
         move_cursor = true,
      },
      move = {
         at_edge = "stop",
      },
   },
};
