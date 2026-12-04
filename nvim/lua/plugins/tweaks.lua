return {
	-- Theme
	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		-- tokyonight-night remapped onto the desktop's purple palette (~/dotfiles/dms/theme.json).
		config = function()
			require("tokyonight").setup({
				style = "night",
				on_colors = function(c)
					-- surfaces
					c.bg = "#13111a"
					c.bg_dark = "#0e0c14"
					c.bg_dark1 = "#0e0c14"
					c.bg_float = "#18151f"
					c.bg_popup = "#18151f"
					c.bg_sidebar = "#0e0c14"
					c.bg_statusline = "#18151f"
					c.bg_highlight = "#25202f"
					c.bg_visual = "#3a2c57"
					c.terminal_black = "#2e2839"
					c.fg = "#ddd6ec"
					c.fg_dark = "#a99fc0"
					c.fg_gutter = "#3a3350"
					c.comment = "#6f6588"
					c.dark3 = "#6f6588"
					c.dark5 = "#8b80a5"
					c.border = "#2e2839"
					c.border_highlight = "#9d7cd8"
					-- accents: purples, with pinks so strings/constants/errors stay distinct
					c.blue = "#9d7cd8"
					c.blue0 = "#3a2c57"
					c.blue1 = "#c7b2f0"
					c.blue2 = "#b697ed"
					c.blue5 = "#d4c6f5"
					c.blue6 = "#e4d9fa"
					c.blue7 = "#2c2440"
					c.cyan = "#b9a4e4"
					c.teal = "#a99fc0"
					c.purple = "#b697ed"
					c.magenta = "#c7a2f2"
					c.magenta2 = "#e0789f"
					c.green = "#e8b7d9"
					c.green1 = "#c7b2f0"
					c.green2 = "#9d7cd8"
					c.orange = "#d279e7"
					c.yellow = "#ffd2d9"
					c.red = "#e0789f"
					c.red1 = "#d4597f"
				end,
			})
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
