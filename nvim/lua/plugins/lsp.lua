-- KWK Neovim: language servers & tools (Mason) for everything except C#.
-- C# / Razor / CSHTML use Roslyn through easy-dotnet (lua/plugins/dotnet.lua).
local servers = {
  "vtsls",                 -- TypeScript / JavaScript (VS Code's TS engine)
  "html", "cssls", "jsonls", "yamlls", "eslint",
  "emmet_language_server", -- emmet in html / razor / jsx
  "tailwindcss",
  "lemminx",               -- XML (.props, .targets, .config, .resx)
  "lua_ls",
  "dockerls", "bashls",
}

local tools = {
  -- language servers (Mason package names)
  "vtsls", "html-lsp", "css-lsp", "json-lsp", "yaml-language-server", "eslint-lsp",
  "emmet-language-server", "tailwindcss-language-server", "lemminx", "lua-language-server",
  "dockerfile-language-server", "bash-language-server",
  -- formatters
  "csharpier", "prettierd", "stylua",
  -- treesitter parser compiler (needed by nvim-treesitter main)
  "tree-sitter-cli",
}

return {
  {
    "mason-org/mason.nvim",
    cmd = "Mason",
    lazy = false,                    -- puts Mason's bin/ on PATH early (html server is needed by Razor)
    opts = { ui = { border = "rounded", icons = { package_installed = "✓", package_pending = "➜", package_uninstalled = "✗" } } },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    event = "VeryLazy",
    opts = { ensure_installed = tools, run_on_start = true, start_delay = 2000 },
  },
  { "b0o/SchemaStore.nvim", lazy = true },
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "b0o/SchemaStore.nvim", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      -- appsettings.json, launchSettings.json, global.json, package.json, tsconfig… all get schema completion
      vim.lsp.config("jsonls", {
        settings = { json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } } },
      })
      vim.lsp.config("yamlls", {
        settings = { yaml = { schemaStore = { enable = false, url = "" }, schemas = require("schemastore").yaml.schemas() } },
      })
      vim.lsp.config("emmet_language_server", {
        filetypes = { "html", "css", "scss", "javascriptreact", "typescriptreact", "razor" },
      })
      vim.lsp.config("vtsls", {
        settings = {
          typescript = { inlayHints = { parameterNames = { enabled = "literals" }, variableTypes = { enabled = false },
            functionLikeReturnTypes = { enabled = true }, enumMemberValues = { enabled = true } } },
        },
      })
      vim.lsp.config("lua_ls", { settings = { Lua = { hint = { enable = true }, workspace = { checkThirdParty = false } } } })
      vim.lsp.enable(servers)

      -- keys that work for every language (C# included)
      local map = vim.keymap.set
      map({ "n", "x" }, "<A-CR>", vim.lsp.buf.code_action, { desc = "Show context actions (Alt+Enter)" })
      map({ "n", "x" }, "<leader>la", vim.lsp.buf.code_action, { desc = "Code actions (Alt+Enter)" })
      map("n", "<F2>", vim.lsp.buf.rename, { desc = "Rename (Shift+F6)" })
      map("n", "<leader>lr", vim.lsp.buf.rename, { desc = "Rename (Shift+F6)" })
      map("n", "<leader>ll", vim.lsp.codelens.run, { desc = "Run code lens (run/debug test, usages)" })
      map("n", "K", function() vim.lsp.buf.hover({ border = "rounded" }) end, { desc = "Quick documentation (Ctrl+Q)" })
      map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Parameter info (Ctrl+P)" })
      map("n", "<leader>lR", "<cmd>LspRestart<cr>", { desc = "Restart language servers" })
      map("n", "<leader>li", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })
    end,
  },
}
