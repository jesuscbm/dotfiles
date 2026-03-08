return {
    {
        "williamboman/mason.nvim",
        build = ":MasonUpdate",
        config = function()
            require("mason").setup()
        end,
    },
    {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { 
            "williamboman/mason.nvim",
            "neovim/nvim-lspconfig",
            "hrsh7th/cmp-nvim-lsp",
        },
        config = function()
            -- 1. Iconos de Diagnóstico
            local signs = { ERROR = "", WARN = "", INFO = "", HINT = "" }
            local diagnostic_signs = {}
            for type, icon in pairs(signs) do
                diagnostic_signs[vim.diagnostic.severity[type]] = icon
            end
            vim.diagnostic.config({ signs = { text = diagnostic_signs } })

            -- 2. Setup mason-lspconfig (clangd omitido)
            require("mason-lspconfig").setup({
                -- ensure_installed = { "clangd" },
                automatic_installation = true,
            })

            -- 3. Get cmp capabilities
            local capabilities = require("cmp_nvim_lsp").default_capabilities()

            -- 4. Extraemos los atajos e integraciones visuales a una función reutilizable
            local custom_on_attach = function(client, bufnr)
                local builtin = require("telescope.builtin")
                local map = function(keys, func, desc)
                    vim.keymap.set("n", keys, func, { buffer = bufnr, silent = true, desc = desc })
                end

                -- Atajos base
                map("gd", builtin.lsp_definitions, "[G]oto [D]efinition")
                map("gr", builtin.lsp_references, "[G]oto [R]eferences")
                map("gI", builtin.lsp_implementations, "[G]oto [I]mplementation")
                map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
                map("<leader>D", builtin.lsp_type_definitions, "Type [D]efinition")
                map("<leader>ds", builtin.lsp_document_symbols, "[D]ocument [S]ymbols")
                map("<leader>ws", builtin.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")
                map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
                map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
                map("K", vim.lsp.buf.hover, "Hover Documentation")

                -- Resaltado automático de la palabra bajo el cursor
                if client and client.server_capabilities.documentHighlightProvider then
                    local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
                    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                        buffer = bufnr,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.document_highlight,
                    })
                    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                        buffer = bufnr,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.clear_references,
                    })
                    vim.api.nvim_create_autocmd("LspDetach", {
                        group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
                        callback = function(event)
                            vim.lsp.buf.clear_references()
                            vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event.buf })
                        end,
                    })
                end

                -- Inlay Hints (Pistas de tipos integradas en el código)
                if client and client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
                    map("<leader>th", function()
                        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }))
                    end, "[T]oggle Inlay [H]ints")
                end
            end

            -- 5. Attach handlers para los servidores que sí gestione Mason
            require("mason-lspconfig").setup({
                handlers = {
                    function(server)
                        vim.lsp.config(server, {
                            capabilities = capabilities,
                            on_attach = custom_on_attach,
                        })
                        vim.lsp.enable(server)
                    end,
                }
            })

            -- 6. CONFIGURACIÓN DEL CLANGD NATIVO (Bypass de Mason)
            vim.lsp.config("clangd", {
                capabilities = capabilities,
                on_attach = custom_on_attach,
                cmd = { "clangd", "--background-index" },
                init_options = {
                    -- fallbackFlags = { "-std=c++20" },
                },
            })
            vim.lsp.enable("clangd") -- Añadido para arrancar el servidor
        end,
    }
}
