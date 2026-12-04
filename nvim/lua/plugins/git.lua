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
		config = function(_, opts)
			require("gitsigns").setup(opts)
			-- Atajo para el Blamer: Muestra quién escribió la línea y cuándo
			vim.keymap.set(
				"n",
				"<leader>Gb",
				":Gitsigns toggle_current_line_blame<CR>",
				{ desc = "[G]it [B]lame inline" }
			)
		end,
	},

	-- 2. Merge Conflicts handling
	{
		"akinsho/git-conflict.nvim",
		version = "*",
		config = function()
			require("git-conflict").setup({
				default_mappings = false,
			})

			local map = vim.keymap.set
			map("n", "<leader>co", "<cmd>GitConflictChooseOurs<CR>", { desc = "Choose ours" })
			map("n", "<leader>ct", "<cmd>GitConflictChooseTheirs<CR>", { desc = "Choose theirs" })
			map("n", "<leader>cb", "<cmd>GitConflictChooseBoth<CR>", { desc = "Choose both" })
			map("n", "<leader>c0", "<cmd>GitConflictChooseNone<CR>", { desc = "Choose none" })
			map("n", "<leader>cn", "<cmd>GitConflictNextConflict<CR>", { desc = "Next conflict" })
			map("n", "<leader>cN", "<cmd>GitConflictPrevConflict<CR>", { desc = "Previous conflict" })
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
