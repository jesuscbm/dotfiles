local vim = vim
local lspconfig = require("lspconfig")

-- 1. Configuración de Signos de Diagnóstico
local signs = { ERROR = "", WARN = "", INFO = "", HINT = "" }
local diagnostic_signs = {}
if vim.g.have_nerd_font then
	for type, icon in pairs(signs) do
		diagnostic_signs[vim.diagnostic.severity[type]] = icon
	end
	vim.diagnostic.config({ signs = { text = diagnostic_signs } })
end

-- 2. Capabilities (Modernizado para nvim-cmp)
local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities = vim.tbl_deep_extend("force", capabilities, require("cmp_nvim_lsp").default_capabilities())

-- 3. Autocomandos LspAttach (Keymaps y Highlights)
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
	callback = function(event)
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		local builtin = require("telescope.builtin")
		map("gd", builtin.lsp_definitions, "[G]oto [D]efinition")
		map("gr", builtin.lsp_references, "[G]oto [R]eferences")
		map("gI", builtin.lsp_implementations, "[G]oto [I]mplementation")
		map("<leader>D", builtin.lsp_type_definitions, "Type [D]efinition")
		map("<leader>ds", builtin.lsp_document_symbols, "[D]ocument [S]ymbols")
		map("<leader>ws", builtin.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")
		map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
		map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")
		map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client.server_capabilities.documentHighlightProvider then
			local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				buffer = event.buf,
				group = highlight_augroup,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				buffer = event.buf,
				group = highlight_augroup,
				callback = vim.lsp.buf.clear_references,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
				callback = function(event2)
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
				end,
			})
		end

		if client and client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
			map("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
			end, "[T]oggle Inlay [H]ints")
		end
	end,
})

-- 4. Definición de Servidores (LSP SOLAMENTE)
local servers = {
	clangd = { cmd = { "clangd", "--background-index" } },
	pyright = {},
	rust_analyzer = {},
	bashls = {},
	texlab = {},
	lua_ls = {
		settings = {
			Lua = {
				completion = { callSnippet = "Replace" },
				diagnostics = { globals = { "vim" } },
				workspace = { checkThirdParty = false },
				telemetry = { enable = false },
			},
		},
	},
}

-- 5. Mason Setup
require("mason").setup()

-- Lista mixta para instalar (LSPs + Tools)
local ensure_installed = vim.tbl_keys(servers or {})
vim.list_extend(ensure_installed, {
	"stylua", -- Formateador
	"shellcheck", -- Linter
})

-- Mason Tool Installer se encarga de instalarlos todos
require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

-- Mason LSPConfig SOLO configura los LSPs
require("mason-lspconfig").setup({
	handlers = {
		function(server_name)
			if server_name == "stylua" then
				return
			end

			local server = servers[server_name] or {}
			server.capabilities = vim.tbl_deep_extend(
				"force",
				{},
				require("cmp_nvim_lsp").default_capabilities(),
				server.capabilities or {}
			)
			lspconfig[server_name].setup(server)
		end,
	},
})

-- 6. Configuración de Formateo (Conform)
pcall(function()
	require("conform").setup({
		notify_on_error = false,
		format_on_save = {
			timeout_ms = 500,
			lsp_fallback = true,
		},
		formatters_by_ft = {
			lua = { "stylua" },
		},
	})
end)

-- 7. Configuración Typst
require("typst-preview").setup({
	open_cmd = '/usr/bin/librewolf "%s" > /dev/null',
	dependencies_bin = {
		["tinymist"] = nil,
		["websocat"] = nil,
	},
	get_root = function(path_of_main_file)
		return os.getenv("TYPST_ROOT") or vim.fn.fnamemodify(path_of_main_file, ":p:h")
	end,
})

-- 8. FZF / Trouble
pcall(function()
	local config = require("fzf-lua.config")
	local actions = require("trouble.sources.fzf").actions
	config.defaults.actions.files["ctrl-t"] = actions.open
end)
