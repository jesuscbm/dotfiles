local opt = vim.opt

-- QoL Defaults
opt.number = true
opt.relativenumber = true
opt.splitbelow = true
opt.splitright = true
opt.wrap = false
opt.scrolloff = 8 -- Keep 8 lines above/below cursor
opt.termguicolors = true
opt.ignorecase = true
opt.smartcase = true
opt.updatetime = 250 -- Faster completion and CursorHold
opt.undofile = true  -- Persistent undo across sessions

-- Indentation
opt.shiftwidth = 4
opt.tabstop = 4
opt.expandtab = false

opt.clipboard = "unnamedplus"

-- Detect if running over SSH and enable OSC52 clipboard
if os.getenv("SSH_TTY") or os.getenv("SSH_CLIENT") then
    vim.g.clipboard = {
        name = 'OSC 52',
        copy = {
            ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
            ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
        },
        paste = {
            ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
            ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
        },
    }
end

-- Dedicated Python venv for Neovim's python3 provider (pynvim, jupyter_client,
-- jupytext, ...). Used by molten-nvim / jupytext.nvim for .ipynb support.
-- Recreate with:
--   python3 -m venv ~/.virtualenvs/neovim
--   ~/.virtualenvs/neovim/bin/pip install pynvim jupyter_client ipykernel jupytext nbformat cairosvg pyperclip pillow
local nvim_venv = vim.fn.expand("~/.virtualenvs/neovim")
if vim.fn.executable(nvim_venv .. "/bin/python") == 1 then
    vim.g.python3_host_prog = nvim_venv .. "/bin/python"
    -- Append (not prepend) so project venvs/pyenv keep priority; this only
    -- makes `jupytext` reachable as a fallback.
    vim.env.PATH = vim.env.PATH .. ":" .. nvim_venv .. "/bin"
end
