return {
    "folke/persistence.nvim",
    event = "BufReadPre", -- Solo empieza a registrar cuando abres un archivo real
    opts = { 
        -- Qué elementos guardar en la sesión
        options = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp" } 
    },
    keys = {
        { "<leader>qs", function() require("persistence").load() end, desc = "[Q]uit: Restore [S]ession (Directorio actual)" },
        { "<leader>ql", function() require("persistence").load({ last = true }) end, desc = "[Q]uit: Restore [L]ast session" },
        { "<leader>qd", function() require("persistence").stop() end, desc = "[Q]uit: [D]on't save current session" },
    },
}
