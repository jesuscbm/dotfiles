return {
  -- GitHub Copilot
  --[[
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        suggestion = {
          enabled = true,
          auto_trigger = true,
          keymap = {
            accept = "<Tab>",
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-e>",
          },
        },
        panel = { enabled = false },
      })
    end,
  },
  ]]--

  -- Codeium
  -- Uncomment the block below and comment Copilot above to swap
  {
    "Exafunction/codeium.nvim",
    -- Disabled: with virtual_text and the cmp source both off it did nothing,
    -- yet its language server crashed on every InsertEnter
    -- ("codeium/api.lua:237: attempt to concatenate local 'v'").
    -- Set to true (and enable virtual_text or the cmp source) to use it.
    enabled = false,
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    event = "InsertEnter",
    config = function()
      require("codeium").setup({
        enable_cmp_source = false,
		enabled=false,
        virtual_text = {
          enabled = false,
          manual_text = false,
          idle_delay = 75,
          key_bindings = {
            accept = "<Tab>",
            next = "<C-s>",
            prev = "<M-[>",
            clear = "<C-e>",
          }
        }
      })
    end
  },
}
