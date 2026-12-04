local map = vim.keymap.set
local opts = { silent = true }

-- Leader variables
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-------------------------------------------------------------------------------
-- Custom Commands (W, Wq, Q)
-------------------------------------------------------------------------------
vim.api.nvim_create_user_command("W", "w", {})
vim.api.nvim_create_user_command("Wq", "wq", {})
vim.api.nvim_create_user_command("WQ", "wq", {})
vim.api.nvim_create_user_command("Q", "q", {})

-------------------------------------------------------------------------------
-- Movement & Editing QoL
-------------------------------------------------------------------------------
-- Deal with word wrap (move by visual lines unless a count is provided)
map("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map("n", "gj", "j", opts)
map("n", "gk", "k", opts)

-- Insert empty lines with count support (e.g., 3ñ adds 3 lines)
map("n", "ñ", function() vim.cmd("call append(line('.'), repeat([''], v:count1))") end, { desc = "Add line(s) below" })
map("n", "Ñ", function() vim.cmd("call append(line('.')-1, repeat([''], v:count1))") end, { desc = "Add line(s) above" })

-- Undo/Redo in insert mode
map("i", "<C-z>", "<C-o>u", opts)
map("i", "<C-y>", "<C-o><C-r>", opts)

-- Split long lines manually
map("n", "<leader>gq", function() vim.cmd([[silent! execute 'g/.\{80\}/normal gqq']]) end, { desc = "Split long lines (80 chars)" })

-------------------------------------------------------------------------------
-- Black Hole Registers (Delete/Change without polluting clipboard)
-------------------------------------------------------------------------------
map({ "n", "v" }, "x", '"_x', opts)
map({ "n", "v" }, "X", '"_X', opts)
map({ "n", "v" }, "c", '"_c', opts)
map({ "n", "v" }, "C", '"_C', opts)
map("n", "cc", '"_cc', opts)
map("x", "p", '"_dP', { desc = "Paste without overwriting register" })

-------------------------------------------------------------------------------
-- Quickfix Navigation
-------------------------------------------------------------------------------
map("n", "çq", "<cmd>cnext<CR>", { desc = "Next quickfix item" })
map("n", "çQ", "<cmd>cprev<CR>", { desc = "Previous quickfix item" })
map("n", "ço", "<cmd>copen<CR>", { desc = "Open quickfix list" })
map("n", "çc", "<cmd>cclose<CR>", { desc = "Close quickfix list" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

-------------------------------------------------------------------------------
-- Visual Search (* and # for selected text)
-------------------------------------------------------------------------------
-- Replaces the clunky Vimscript VisualSelection function with pure Lua logic
local function visual_search(direction)
    return function()
        vim.cmd('noau normal! "vy')
        local text = vim.fn.getreg('v'):gsub("\n$", "")
        -- \V = very nomagic: only "\" and "/" need escaping; newlines become \n
        local pattern = "\\V" .. vim.fn.escape(text, "\\/"):gsub("\n", "\\n")
        vim.fn.setreg('/', pattern)
        vim.v.searchforward = direction == '/' and 1 or 0
        vim.o.hlsearch = true
        pcall(vim.cmd, 'normal! n')
    end
end
map("x", "*", visual_search('/'), { desc = "Search forward for visual selection" })
map("x", "#", visual_search('?'), { desc = "Search backward for visual selection" })

-------------------------------------------------------------------------------
-- UI Toggles
-------------------------------------------------------------------------------
map("n", "<C-t>", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle NvimTree" })
map("n", "<F8>", "<cmd>TagbarToggle<CR>", { desc = "Toggle Tagbar" })

-------------------------------------------------------------------------------
-- Autocmds
-------------------------------------------------------------------------------
vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
    callback = function()
        vim.hl.on_yank()
    end,
})
