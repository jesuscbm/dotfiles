return {
	"stevearc/conform.nvim",
	event = { "BufReadPre", "BufNewFile" },
	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = { "n", "v" },
			desc = "[F]ormat buffer",
		},
	},
	opts = {
		format_on_save = nil,
		formatters_by_ft = {
			-- C/C++
			c = { "clang-format" },
			cpp = { "clang-format" },

			-- Lua
			lua = { "stylua" },

			-- Ecosistema Web y Archivos de Configuración (Prettier)
			markdown = { "prettier" },
			javascript = { "prettier" },
			typescript = { "prettier" },
			javascriptreact = { "prettier" },
			typescriptreact = { "prettier" },
			html = { "prettier" },
			css = { "prettier" },
			json = { "prettier" },
			yaml = { "prettier" },
			graphql = { "prettier" },

			-- Typst
            typst = { "prettypst" },

			-- Python
			-- Ejecuta isort primero para ordenar imports, luego black para formatear
			python = { "isort", "black" },

			-- Shell Scripting
			sh = { "beautysh" },
			bash = { "beautysh" },
			zsh = { "beautysh" },

			-- Otros lenguajes compilados comunes
			rust = { "rustfmt" },
			go = { "goimports", "gofmt" },

			-- Archivos de configuración específicos
			toml = { "taplo" },
		},
	},
}
