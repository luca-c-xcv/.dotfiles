return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      { "<leader>gb", "<cmd>Gitsigns blame_line<CR>", desc = "Git blame (line, full commit)" },
      { "<leader>gB", "<cmd>Gitsigns toggle_current_line_blame<CR>", desc = "Toggle inline blame" },
      { "<leader>gf", "<cmd>Gitsigns blame<CR>", desc = "Git blame (whole file)" },
    },
    opts = {
      signcolumn = false,
      current_line_blame = true,
      current_line_blame_opts = { delay = 300 },
    },
  },
}
