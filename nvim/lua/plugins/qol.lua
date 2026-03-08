return {
    -- Better syntax highlighting (Essential for C)
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").setup({
                ensure_installed = { "c", "cpp", "lua", "vim", "vimdoc", "bash", "make" },
                highlight = { enable = true },
                indent = { enable = true },
            })
        end,
    },

    -- File Explorer (Mapped to <C-t> in your keymaps)
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("nvim-tree").setup({
                view = { width = 30, side = "left" },
                renderer = { group_empty = true },
                filters = { dotfiles = false },
            })
        end,
    },

    -- Auto-close brackets and quotes
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup({
                check_ts = true, -- Use treesitter to check for a pair
            })
        end
    },

    -- Minimalist Status Line
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("lualine").setup({
                options = {
                    theme = "auto", -- Automatically adapts to the terminal colors we set earlier
                    component_separators = { left = '', right = ''},
                    section_separators = { left = '', right = ''},
                },
            })
        end,
    }
}
