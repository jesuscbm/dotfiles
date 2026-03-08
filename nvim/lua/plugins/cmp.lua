return {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
        "hrsh7th/cmp-buffer",       -- Source for text in buffer
        "hrsh7th/cmp-path",         -- Source for file system paths
        "hrsh7th/cmp-nvim-lsp",     -- Source for LSP
        "L3MON4D3/LuaSnip",         -- Snippet engine
        "saadparwaiz1/cmp_luasnip", -- Autocompletion for snippets
    },
    config = function()
        local cmp = require("cmp")
        local luasnip = require("luasnip")

        cmp.setup({
            snippet = {
                expand = function(args)
                    luasnip.lsp_expand(args.body)
                end,
            },

            mapping = cmp.mapping.preset.insert({
                -- Fallbacks seguros (siempre funcionan en SSH/tmux)
                ["<C-k>"] = cmp.mapping.select_prev_item(),
                ["<C-j>"] = cmp.mapping.select_next_item(),
                ["<CR>"] = cmp.mapping.confirm({ select = false }),

                -- Tus atajos principales
                ["<C-Up>"] = cmp.mapping.select_prev_item(),
                ["<C-Down>"] = cmp.mapping.select_next_item(),
                ["<C-CR>"] = cmp.mapping.confirm({ select = true }),

                -- Mostrar/Ocultar menú
                ["<C-Space>"] = cmp.mapping.complete(),
                ["<C-e>"] = cmp.mapping.abort(),
            }),

            sources = cmp.config.sources({
                { name = "nvim_lsp" },
                { name = "luasnip" },
                { name = "buffer" },
                { name = "path" },
            }),
        })
    end,
}
