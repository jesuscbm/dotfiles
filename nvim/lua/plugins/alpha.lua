return {
    "goolord/alpha-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
        local dashboard = require("alpha.themes.dashboard")

        -- Arte ASCII minimalista de Neovim
        dashboard.section.header.val = {
            "                                                     ",
            "  ███╗   ██╗███████╗ ██████╗ ██╗   ██╗███╗   ███╗  ",
            "  ████╗  ██║██╔════╝██╔═══██╗██║   ██║████╗ ████║  ",
            "  ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██╔████╔██║  ",
            "  ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║╚██╔╝██║  ",
            "  ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║ ╚═╝ ██║  ",
            "  ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝     ╚═╝  ",
            "                                                     ",
        }

        -- Menú interactivo
        dashboard.section.buttons.val = {
            dashboard.button("f", "  Buscar Archivo", ":Telescope find_files <CR>"),
            dashboard.button("n", "  Nuevo Archivo", ":ene <BAR> startinsert <CR>"),
            dashboard.button("r", "  Archivos Recientes", ":Telescope oldfiles <CR>"),
            dashboard.button("s", "  Restaurar Sesión", [[<cmd>lua require("persistence").load()<cr>]]),
            dashboard.button("g", "  Buscar Texto", ":Telescope live_grep <CR>"),
            dashboard.button("c", "  Configuración", ":e ~/.config/nvim/init.lua <CR>"),
            dashboard.button("q", "  Salir", ":qa<CR>"),
        }

        -- Centrar el contenido y aplicar
        dashboard.config.layout[1].val = 8
        require("alpha").setup(dashboard.opts)
    end,
}
