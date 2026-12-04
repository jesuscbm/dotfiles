-- Jupyter notebook (.ipynb) support
--
--   jupytext.nvim : opens .ipynb as Markdown (```python fences) and writes it back as .ipynb
--   molten-nvim   : runs cells in a real Jupyter kernel, shows output inline
--   image.nvim    : renders plots/images in kitty
--   quarto-nvim   : LSP (pyright via otter) inside code cells + cell runner
--   <leader>jw    : open the notebook in JupyterLab (browser); changes saved there reload here
--
-- Requirements: the ~/.virtualenvs/neovim venv (see lua/core/options.lua).
-- After first install run :UpdateRemotePlugins and restart Neovim.
-- To use a project's environment as kernel, inside that env run:
--   pip install ipykernel && python -m ipykernel install --user --name <name>
-- then pick it with <leader>ji (it's auto-selected when $VIRTUAL_ENV matches <name>).

local in_kitty = os.getenv("KITTY_WINDOW_ID") ~= nil
	or (os.getenv("TERM") or ""):match("kitty") ~= nil
	or os.getenv("TERM_PROGRAM") == "WezTerm"
	or os.getenv("TERM_PROGRAM") == "ghostty"

-- Per-notebook glue: quarto/otter, kernel auto-init, output import/export, cell keymaps
local function setup_ipynb_glue()
	local group = vim.api.nvim_create_augroup("user-ipynb", { clear = true })

	-- Registered Jupyter kernels: { name = python_executable }
	local function kernel_pythons()
		local dirs = {
			vim.fn.expand("~/.local/share/jupyter/kernels"),
			vim.fn.expand("~/.virtualenvs/neovim/share/jupyter/kernels"),
			"/usr/local/share/jupyter/kernels",
			"/usr/share/jupyter/kernels",
		}
		local res = {}
		for _, dir in ipairs(dirs) do
			for _, spec in ipairs(vim.fn.glob(dir .. "/*/kernel.json", false, true)) do
				local name = vim.fn.fnamemodify(spec, ":h:t")
				local ok, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(spec), "\n"))
				if ok and type(data) == "table" and data.argv and data.argv[1] and not res[name] then
					res[name] = data.argv[1]
				end
			end
		end
		return res
	end

	-- Project venv: $VIRTUAL_ENV, or a .venv/venv dir above the notebook
	local function project_venv(buf)
		local venv = os.getenv("VIRTUAL_ENV")
			or os.getenv("CONDA_PREFIX")
			or vim.fs.find({ ".venv", "venv" }, {
				upward = true,
				type = "directory",
				path = vim.fs.dirname(vim.api.nvim_buf_get_name(buf)),
			})[1]
		return venv and vim.fs.normalize(vim.uv.fs_realpath(venv) or venv) or nil
	end

	-- Pick a kernel: kernel of the project venv > notebook metadata > ask
	local function init_kernel(buf)
		local ok, available = pcall(vim.fn.MoltenAvailableKernels)
		if not ok then
			vim.notify("molten not ready: run :UpdateRemotePlugins and restart", vim.log.levels.WARN)
			return
		end
		if #vim.fn.MoltenRunningKernels(true) > 0 then
			return -- already attached; never attach a second one (that causes the "select kernel" prompt)
		end

		local wanted
		local venv = project_venv(buf)
		if venv then
			for name, python in pairs(kernel_pythons()) do
				if vim.startswith(vim.fs.normalize(python), venv .. "/") and vim.tbl_contains(available, name) then
					wanted = name
					break
				end
			end
			if not wanted then
				vim.notify(
					("No Jupyter kernel registered for %s. Register it with:\n  %s/bin/python -m ipykernel install --user --name %s"):format(
						venv,
						venv,
						vim.fn.fnamemodify(vim.fs.dirname(venv), ":t")
					),
					vim.log.levels.WARN
				)
			end
		end
		if not wanted then
			local ok_json, nb =
				pcall(vim.json.decode, table.concat(vim.fn.readfile(vim.api.nvim_buf_get_name(buf)), "\n"))
			local ks = ok_json and type(nb) == "table" and nb.metadata and nb.metadata.kernelspec
			if ks and ks.name and vim.tbl_contains(available, ks.name) then
				wanted = ks.name
			end
		end

		vim.cmd(wanted and ("MoltenInit " .. wanted) or "MoltenInit")
	end

	-- Switch kernel: detach the current one first so the buffer keeps exactly one
	local function switch_kernel()
		local ok, running = pcall(vim.fn.MoltenRunningKernels, true)
		if ok and #running > 0 then
			vim.cmd("MoltenDeinit")
		end
		vim.cmd("MoltenInit")
	end

	-- Open in the browser (JupyterLab). One server per project root, reused and
	-- stopped when Neovim exits. Uses the project venv as the "python3" kernel
	-- so notebooks that say "python3" get the project's packages there too.
	local jupyter_ui = "lab" -- or "notebook" for the classic Notebook 7 UI
	local servers = {} -- root -> { job = id, port = n, token = s, pending = { fn... } }

	local function browser_kernel_path(root, venv)
		local py = venv and (venv .. "/bin/python")
		if not py or vim.fn.executable(py) == 0 then
			return nil
		end
		vim.fn.system({ py, "-c", "import ipykernel" })
		if vim.v.shell_error ~= 0 then
			return nil
		end
		local dir = vim.fn.stdpath("cache") .. "/jupyter-path/" .. root:gsub("[/\\]", "_")
		vim.fn.mkdir(dir .. "/kernels/python3", "p")
		vim.fn.writefile({
			vim.json.encode({
				argv = { py, "-Xfrozen_modules=off", "-m", "ipykernel_launcher", "-f", "{connection_file}" },
				display_name = ("Python 3 (%s)"):format(vim.fn.fnamemodify(root, ":t")),
				language = "python",
			}),
		}, dir .. "/kernels/python3/kernel.json")
		return dir
	end

	local function open_in_browser()
		local buf = vim.api.nvim_get_current_buf()
		local file = vim.fs.normalize(vim.uv.fs_realpath(vim.api.nvim_buf_get_name(buf)) or "")
		if vim.bo[buf].modified then
			vim.cmd("write") -- browser should see the latest version
		end
		local venv = project_venv(buf)
		local root = venv and vim.fs.dirname(venv) or vim.fs.dirname(file)
		if not vim.startswith(file, root .. "/") then
			root = vim.fs.dirname(file)
		end

		local function open(srv)
			local rel = file:sub(#root + 2)
			local route = jupyter_ui == "lab" and "lab/tree/" or "notebooks/"
			vim.ui.open(("http://localhost:%d/%s%s?token=%s"):format(srv.port, route, rel, srv.token))
		end

		local srv = servers[root]
		if srv and srv.port then
			return open(srv)
		elseif srv then
			return table.insert(srv.pending, open) -- still starting
		end

		local token = vim.fn.sha256(tostring(vim.uv.hrtime()) .. root):sub(1, 32)
		srv = { token = token, pending = { open } }
		servers[root] = srv
		local env = {}
		local jp = browser_kernel_path(root, venv)
		if jp then
			env.JUPYTER_PATH = jp .. (vim.env.JUPYTER_PATH and (":" .. vim.env.JUPYTER_PATH) or "")
		end
		local function on_output(_, lines)
			if srv.port then
				return
			end
			for _, l in ipairs(lines) do
				local port = l:match("https?://[%w%.%-]+:(%d+)/")
				if port then
					srv.port = tonumber(port)
					vim.schedule(function()
						vim.notify(("Jupyter %s running for %s (port %d)"):format(jupyter_ui, root, srv.port))
						for _, fn in ipairs(srv.pending) do
							fn(srv)
						end
						srv.pending = {}
					end)
					return
				end
			end
		end
		srv.job = vim.fn.jobstart({
			vim.fn.expand("~/.virtualenvs/neovim/bin/jupyter"),
			jupyter_ui,
			"--no-browser",
			"--ServerApp.root_dir=" .. root,
			"--IdentityProvider.token=" .. token,
		}, {
			cwd = root,
			env = env,
			on_stdout = on_output,
			on_stderr = on_output,
			on_exit = function(_, code)
				servers[root] = nil
				if not srv.port then
					vim.schedule(function()
						vim.notify("Jupyter failed to start (exit " .. code .. ")", vim.log.levels.ERROR)
					end)
				end
			end,
		})
		if srv.job <= 0 then
			servers[root] = nil
			vim.notify(
				"Could not start jupyter (is notebook installed in ~/.virtualenvs/neovim?)",
				vim.log.levels.ERROR
			)
		else
			vim.notify("Starting Jupyter " .. jupyter_ui .. "...")
		end
	end

	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		callback = function()
			for _, srv in pairs(servers) do
				if srv.job then
					vim.fn.jobstop(srv.job)
				end
			end
		end,
	})

	-- Reload the buffer when the .ipynb was changed outside Neovim (e.g. saved in the browser)
	local function mark_mtime(buf)
		local st = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
		vim.b[buf].ipynb_mtime = st and st.mtime.sec or nil
	end
	vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
		group = group,
		nested = true, -- so :edit fires jupytext's BufReadCmd
		callback = function()
			local buf = vim.api.nvim_get_current_buf()
			local name = vim.api.nvim_buf_get_name(buf)
			if not name:match("%.ipynb$") then
				return
			end
			local st = vim.uv.fs_stat(name)
			local seen = vim.b[buf].ipynb_mtime
			if not (st and seen) or st.mtime.sec <= seen then
				return
			end
			mark_mtime(buf) -- before :edit, which re-fires BufEnter
			if vim.bo[buf].modified then
				vim.notify("Notebook changed on disk but you have unsaved changes; :e! to reload", vim.log.levels.WARN)
				return
			end
			vim.cmd("edit") -- molten drops the buffer's kernel on reload; re-attach it
			vim.schedule(function()
				init_kernel(buf)
				pcall(vim.cmd, "MoltenImportOutput")
				vim.notify("Notebook reloaded (changed on disk)")
			end)
		end,
	})

	vim.api.nvim_create_autocmd("BufEnter", {
		group = group,
		pattern = "*.ipynb",
		callback = function(args)
			if vim.b[args.buf].ipynb_setup then
				return
			end
			vim.b[args.buf].ipynb_setup = true
			mark_mtime(args.buf)

			-- LSP inside cells + quarto cell runner
			local quarto_ok, quarto = pcall(require, "quarto")
			if quarto_ok then
				quarto.activate()
			end

			local function bmap(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, silent = true, desc = desc })
			end
			if quarto_ok then
				local runner = require("quarto.runner")
				bmap("n", "<leader>jr", runner.run_cell, "[J]upyter: [R]un cell")
				bmap("n", "<leader>ja", runner.run_above, "[J]upyter: run cell and [A]bove")
				bmap("n", "<leader>jA", runner.run_all, "[J]upyter: run [A]ll cells")
			end
			bmap("n", "<leader>ji", switch_kernel, "[J]upyter: pick/switch kernel")
			bmap("n", "<leader>jw", open_in_browser, "[J]upyter: open notebook in bro[W]ser")

			-- Cell navigation (ç-prefix, like the quickfix maps; no [ ] on a Spanish layout)
			local cell_start = "^```{\\?python"
			bmap("n", "çj", function()
				if vim.fn.search(cell_start, "W") > 0 then
					vim.cmd("normal! j")
				end
			end, "Next cell")
			bmap("n", "çk", function()
				local cur = vim.fn.search(cell_start, "bcnW") -- fence of the current cell
				local prev = cur > 0
						and vim.fn.search(cell_start, "bnW", 0, 0, function()
							return vim.fn.line(".") >= cur and 1 or 0
						end)
					or 0
				if prev > 0 then
					vim.api.nvim_win_set_cursor(0, { prev + 1, 0 })
				end
			end, "Previous cell")
			bmap("n", "<leader>jc", function()
				local row = vim.fn.search("^```\\s*$", "nW") -- end of current cell
				row = row > 0 and row or vim.api.nvim_buf_line_count(0)
				vim.api.nvim_buf_set_lines(0, row, row, false, { "", "```python", "", "```" })
				vim.api.nvim_win_set_cursor(0, { row + 3, 0 })
			end, "[J]upyter: new [C]ell below")

			-- Kernel + previously saved outputs
			vim.schedule(function()
				init_kernel(args.buf)
				pcall(vim.cmd, "MoltenImportOutput")
			end)
		end,
	})

	-- Save outputs back into the .ipynb
	vim.api.nvim_create_autocmd("BufWritePost", {
		group = group,
		pattern = "*.ipynb",
		callback = function(args)
			local ok, running = pcall(vim.fn.MoltenRunningKernels, true)
			if ok and #running > 0 then
				pcall(vim.cmd, "MoltenExportOutput!")
			end
			mark_mtime(args.buf) -- our own write is not an "external change"
		end,
	})
end

return {
	{
		"GCBallesteros/jupytext.nvim",
		lazy = false, -- must register its BufReadCmd for *.ipynb before files are opened
		opts = {
			style = "markdown",
			output_extension = "md",
			force_ft = "markdown",
		},
	},

	{
		"3rd/image.nvim",
		cond = in_kitty,
		build = false, -- uses the magick CLI, no luarocks needed
		opts = {
			backend = "kitty",
			processor = "magick_cli",
			integrations = {
				markdown = { enabled = false }, -- molten handles notebook images
			},
			max_width = 100,
			max_height = 12,
			max_height_window_percentage = math.huge,
			max_width_window_percentage = math.huge,
			window_overlap_clear_enabled = true,
			window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
		},
	},

	{
		"benlubas/molten-nvim",
		version = "^1.0.0",
		lazy = false,
		build = ":UpdateRemotePlugins",
		dependencies = { "3rd/image.nvim" },
		init = function()
			vim.g.molten_image_provider = in_kitty and "image.nvim" or "none"
			vim.g.molten_output_win_max_height = 20
			vim.g.molten_auto_open_output = false
			vim.g.molten_wrap_output = true
			vim.g.molten_virt_text_output = true
			vim.g.molten_virt_lines_off_by_1 = true -- output below the closing ``` fence
		end,
		config = function()
			local map = function(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
			end
			map("n", "<leader>ji", "<cmd>MoltenInit<CR>", "[J]upyter: [I]nit kernel")
			map("n", "<leader>jl", "<cmd>MoltenEvaluateLine<CR>", "[J]upyter: run [L]ine")
			map("v", "<leader>jr", ":<C-u>MoltenEvaluateVisual<CR>gv<Esc>", "[J]upyter: [R]un selection")
			map("n", "<leader>je", "<cmd>MoltenReevaluateCell<CR>", "[J]upyter: r[E]-run cell")
			map("n", "<leader>jo", "<cmd>noautocmd MoltenEnterOutput<CR>", "[J]upyter: enter [O]utput")
			map("n", "<leader>jh", "<cmd>MoltenHideOutput<CR>", "[J]upyter: [H]ide output")
			map("n", "<leader>jd", "<cmd>MoltenDelete<CR>", "[J]upyter: [D]elete cell output")
			map("n", "<leader>jx", "<cmd>MoltenInterrupt<CR>", "[J]upyter: interrupt kernel")
			map("n", "<leader>jR", "<cmd>MoltenRestart!<CR>", "[J]upyter: [R]estart kernel")
			map("n", "<leader>jb", "<cmd>MoltenOpenInBrowser<CR>", "[J]upyter: open output in [B]rowser")

			setup_ipynb_glue()
		end,
	},
}
