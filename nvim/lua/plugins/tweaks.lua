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
			require("mini.ai").setup() -- Smarter text objects (e.g., va) )
			require("mini.comment").setup() -- gcc to comment, gc to comment visual block
			require("mini.indentscope").setup() -- Visualizes the current scope
			require("mini.cursorword").setup() -- Highlights occurrences of word under cursor
			require("mini.surround").setup() -- cs"' (change " to ')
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
				end,
			})

			-- Keymaps specifically for folding
			vim.keymap.set("n", "zR", require("ufo").openAllFolds, { desc = "Open all folds" })
			vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { desc = "Close all folds" })
		end,
	},
	{
		"folke/zen-mode.nvim",
		cmd = "ZenMode",
		keys = {
			{ "<leader>zz", "<cmd>ZenMode<cr>", desc = "Toggle Zen Mode" },
		},
		opts = {
			window = {
				backdrop = 0.95, -- shade the backdrop of the Zen window
				width = 80, -- fixed column width
				height = 1, -- 1 = full height
				options = {
					signcolumn = "no",
					number = false,
					relativenumber = false,
					cursorline = false,
					cursorcolumn = false,
					foldcolumn = "0",
					list = false,
				},
			},
			plugins = {
				options = {
					enabled = true,
					ruler = false,
					showcmd = false,
					laststatus = 0, -- hide statusline
				},
				twilight = { enabled = false }, -- set to true if using twilight.nvim
				gitsigns = { enabled = false }, -- disable git signs in zen mode
			},
			on_open = function()
				-- Enable soft-wrapping inside Zen Mode
				vim.opt_local.wrap = true
				vim.opt_local.linebreak = true
			end,
		},
	},
}
