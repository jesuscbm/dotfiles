return {
	-- 1. Git integration in the gutter
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			signs = {
				add = { text = "│" },
				change = { text = "│" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},
		},
		config = function()
			require("gitsigns").setup()
			-- Atajo para el Blamer: Muestra quién escribió la línea y cuándo
			vim.keymap.set(
				"n",
				"<leader>Gb",
				":Gitsigns toggle_current_line_blame<CR>",
				{ desc = "[G]it [B]lame inline" }
			)
		end,
	},

	-- 2. Manejo de Merge Conflicts directamente en el código
	{
		"akinsho/git-conflict.nvim",
		version = "*",
		config = function()
			require("git-conflict").setup({
				default_mappings = true,
				-- Atajos por defecto que te añade:
				-- co (choose ours)   -> Elige tus cambios
				-- ct (choose theirs) -> Elige sus cambios
				-- cb (choose both)   -> Mantén ambos
				-- c0 (choose none)   -> Borra ambos
				-- ]x / [x            -> Salta al siguiente/anterior conflicto
			})
		end,
	},

	-- 3. Diffview: Visor visual de diferencias e historial completo
	{
		"sindrets/diffview.nvim",
		keys = {
			{ "<leader>Gd", "<cmd>DiffviewOpen<CR>", desc = "[G]it [D]iff Open" },
			{ "<leader>Gx", "<cmd>DiffviewClose<CR>", desc = "[G]it Diff Close" },
			{ "<leader>Gh", "<cmd>DiffviewFileHistory %<CR>", desc = "[G]it [H]istory (Archivo actual)" },
		},
	},
}
