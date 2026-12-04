return {
    -- Better syntax highlighting (Essential for C)
    -- NOTE: the `main` branch is a rewrite: setup() no longer accepts
    -- ensure_installed/highlight/indent. Parsers are installed with install()
    -- and highlighting/indent are enabled per-buffer via a FileType autocmd.
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- main branch does not support lazy-loading
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            ts.setup()
            ts.install({
                "c", "cpp", "lua", "vim", "vimdoc", "bash", "make",
                "python", "markdown", "markdown_inline", "yaml", "json",
            })

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang or not vim.treesitter.language.add(lang) then
                        return -- no parser installed for this filetype
                    end
                    pcall(vim.treesitter.start, args.buf, lang)
                    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end,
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
