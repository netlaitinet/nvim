return {
   {
      "stevearc/oil.nvim",
      lazy = false,
      opts = {},
      keys = {
         {
            "<leader>o",
            "<Cmd>Oil<CR>",
            desc = "Open parent directory",
         },
         {
            "<leader>e",
            function()
               require("oil").open()
            end,
            desc = "Browse current directory",
         },
      },
   },
   {
      "ibhagwan/fzf-lua",
      keys = {
         {
            "<leader>ff",
            function()
               require("fzf-lua").files()
            end,
            desc = "Find file",
         },
         {
            "<leader>fr",
            function()
               require("fzf-lua").oldfiles()
            end,
            desc = "Find recent file",
         },
      },
      opts = {},
   },
   {
      "mason-org/mason-lspconfig.nvim",
      init = function()
         local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
         local arduino_language_server = vim.fn.expand("~/arduino-language-server_eglotfix/arduino-language-server")
         vim.lsp.config("arduino_language_server", {
            cmd = {
               arduino_language_server,
               "-cli", vim.fn.exepath("arduino-cli"),
               "-cli-config", vim.fn.expand("~/.arduino15/arduino-cli.yaml"),
               "-clangd", mason_bin .. "/clangd",
               "-fqbn", "arduino:avr:uno",
            },
         })
      end,
      opts = {
	 ensure_installed = {
	    "lua_ls",
	    "openscad_lsp",
	    "pyright",
	    "clangd",
	    "jdtls",
	 },
      },
      dependencies = {
	 { "mason-org/mason.nvim", opts = {} },
	 "neovim/nvim-lspconfig",
      },
   },
}
