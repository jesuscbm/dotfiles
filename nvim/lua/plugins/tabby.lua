return {
    "nanozuki/tabby.nvim",
    event = "VimEnter",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
        require("tabby").setup({
            preset = "active_wins_at_tail",
        })
        -- QoL keymaps to move between tabs quickly
        vim.keymap.set("n", "<S-h>", "<cmd>tabprevious<CR>", { silent = true, desc = "Previous tab" })
        vim.keymap.set("n", "<S-l>", "<cmd>tabnext<CR>", { silent = true, desc = "Next tab" })
    end,
}
