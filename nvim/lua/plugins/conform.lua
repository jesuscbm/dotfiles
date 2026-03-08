return {
    "stevearc/conform.nvim",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({ async = true, lsp_fallback = true })
            end,
            mode = { "n", "v" },
            desc = "[F]ormat buffer",
        },
    },
    opts = {
        -- Explicitly disable auto-format on save
        format_on_save = nil,
        
        -- Map languages to their formatters
        formatters_by_ft = {
            c = { "clang-format" },
            cpp = { "clang-format" },
            -- You can add stylua here later if you want to format these Lua config files
            lua = { "stylua" }, 
        },
    },
}
