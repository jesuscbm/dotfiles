return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    init = function()
        vim.o.timeout = true
        vim.o.timeoutlen = 300 -- Wait 300ms before showing the popup
    end,
    opts = {
        -- Default settings are usually perfect, but you can customize here
    }
}
