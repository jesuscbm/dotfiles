return {
    "jedrzejboczar/possession.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "PossessionSave", "PossessionLoad", "Telescope" },
    config = function()
        require("possession").setup({
            autosave = {
                current = true, -- Automatically save the active session before quitting
            },
        })
        -- Load Telescope extension for a visual session picker
        pcall(function() require("telescope").load_extension("possession") end)
    end,
    keys = {
        -- List and load sessions via Telescope
        { "<leader>qs", "<cmd>Telescope possession list<CR>", desc = "[Q]uit: Select [S]ession" },
        -- Prompt for a custom name to save multiple sessions in one folder
        { "<leader>qw", function()
            vim.ui.input({ prompt = "Session name: " }, function(name)
                if name then vim.cmd("PossessionSave " .. name) end
            end)
        end, desc = "[Q]uit: [W]rite named session" },
        { "<leader>qd", "<cmd>PossessionDelete<CR>", desc = "[Q]uit: [D]elete session" },
    },
}
