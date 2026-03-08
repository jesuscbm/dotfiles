return {
    -- Theme
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd([[colorscheme tokyonight-night]])
        end,
    },

    -- Tagbar (You already mapped <F8> to this)
    { "preservim/tagbar" },

    -- Undotree (Visualize persistent undo history)
    {
        "mbbill/undotree",
        keys = { { "<leader>u", vim.cmd.UndotreeToggle, desc = "Toggle UndoTree" } },
    },

    -- Highlight hex/rgb color codes directly in code
    {
        "brenoprata10/nvim-highlight-colors",
        config = function()
            require("nvim-highlight-colors").setup({})
        end,
    },

    -- Mini Suite (Lightweight QoL tools)
    {
        "echasnovski/mini.nvim",
        version = "*",
        config = function()
            require("mini.ai").setup()          -- Smarter text objects (e.g., va) )
            require("mini.comment").setup()     -- gcc to comment, gc to comment visual block
            require("mini.indentscope").setup() -- Visualizes the current scope
            require("mini.cursorword").setup()  -- Highlights occurrences of word under cursor
            require("mini.surround").setup()    -- cs"' (change " to ')
        end,
    },

    -- Modern Folding (Treesitter based)
    {
        "kevinhwang91/nvim-ufo",
        dependencies = { "kevinhwang91/promise-async" },
        config = function()
            vim.o.foldcolumn = "0"
            vim.o.foldlevel = 99
            vim.o.foldlevelstart = 99
            vim.o.foldenable = true
            
            require("ufo").setup({
                provider_selector = function(bufnr, filetype, buftype)
                    return { "treesitter", "indent" }
                end
            })
            
            -- Keymaps specifically for folding
            vim.keymap.set('n', 'zR', require('ufo').openAllFolds, { desc = "Open all folds" })
            vim.keymap.set('n', 'zM', require('ufo').closeAllFolds, { desc = "Close all folds" })
        end,
    }
}
