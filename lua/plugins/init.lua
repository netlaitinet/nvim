return {
   {
      "mason-org/mason-lspconfig.nvim",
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
