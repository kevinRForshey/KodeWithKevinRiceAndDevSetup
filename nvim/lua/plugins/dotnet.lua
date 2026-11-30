-- KWK Neovim: .NET — Roslyn LSP (C#, Razor, CSHTML), build/run/watch, Rider-style test runner,
-- NuGet, user-secrets, EF Core, netcoredbg debugging with a VS-style UI, and .http requests.
local function dn(cmd) return function() vim.cmd("Dotnet " .. cmd) end end

return {
  -- ── easy-dotnet: the ".NET brain" ──────────────────────────────────
  {
    "GustavEikaas/easy-dotnet.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "folke/snacks.nvim", "mfussenegger/nvim-dap" },
    lazy = false,   -- needed early: preloads Roslyn, statusline components, project filetypes
    opts = {
      picker = "snacks",
      lsp = {
        enabled = true,
        preload_roslyn = true,
        roslynator_enabled = true,              -- 500+ extra analyzers/refactorings (Rider-level inspections)
        easy_dotnet_analyzer_enabled = true,
        easy_dotnet_extension_enabled = true,   -- needed for the two below
        enhanced_rename = true,                 -- renaming a class renames its file (like Rider)
        create_type_from_usage = true,          -- "create class Foo in new file" quick-fix
        auto_refresh_codelens = true,
        razor = { enabled = true },
      },
      debugger = {
        engine = "netcoredbg",
        console = "integratedTerminal",
        auto_register_dap = true,
        mem_cpu_usage = true,
      },
      test_runner = {
        viewmode = "float",
        auto_start_testrunner = true,
        mappings = {
          -- in a test file (buffer)
          run_test_from_buffer = { lhs = "<leader>tr", desc = "Run test under cursor" },
          run_all_tests_from_buffer = { lhs = "<leader>tf", desc = "Run all tests in file" },
          debug_test_from_buffer = { lhs = "<leader>td", desc = "Debug test under cursor" },
          peek_stack_trace_from_buffer = { lhs = "<leader>tp", desc = "Peek stack trace" },
          -- inside the test runner window
          run = { lhs = "r", desc = "Run" },
          run_all = { lhs = "R", desc = "Run all" },
          debug_test = { lhs = "d", desc = "Debug" },
          peek_stacktrace = { lhs = "p", desc = "Peek stack trace" },
          go_to_file = { lhs = "g", desc = "Go to file" },
          get_build_errors = { lhs = "e", desc = "Build errors" },
        },
      },
      auto_bootstrap_namespace = { type = "file_scoped", enabled = true },
      enable_filetypes = true,
      csproj_mappings = true,
      notifications = { handler = false },     -- progress shows in the statusline instead
    },
    keys = {
      { "<leader>nb", dn("build"), desc = "Build project" },
      { "<leader>nB", dn("build solution quickfix"), desc = "Build solution → problems" },
      { "<leader>nr", dn("run"), desc = "Run project" },
      { "<leader>nR", dn("run profile"), desc = "Run with launch profile" },
      { "<leader>nw", dn("watch"), desc = "Hot reload (dotnet watch)" },
      { "<leader>nd", dn("debug"), desc = "Debug project" },
      { "<leader>nt", dn("testrunner"), desc = "Unit test explorer" },
      { "<leader>nT", dn("test solution"), desc = "Run all tests (solution)" },
      { "<leader>na", dn("add package"), desc = "Add NuGet package" },
      { "<leader>nA", dn("remove package"), desc = "Remove NuGet package" },
      { "<leader>no", dn("outdated"), desc = "Outdated packages" },
      { "<leader>ns", dn("secrets"), desc = "User secrets" },
      { "<leader>nn", dn("new"), desc = "New project / item" },
      { "<leader>nS", dn("solution select"), desc = "Choose solution" },
      { "<leader>nc", dn("clean"), desc = "Clean" },
      { "<leader>nx", dn("restore"), desc = "Restore packages" },
      { "<leader>ne", dn("diagnostic"), desc = "Solution-wide errors & warnings" },
      { "<leader>nu", dn("lsp fixusings"), desc = "Fix usings" },
      { "<leader>nm", dn("ef migrations add"), desc = "EF: add migration" },
      { "<leader>nM", dn("ef database update"), desc = "EF: update database" },
      { "<leader>nj", dn("terminal toggle"), desc = "Build/run output panel" },
      { "<leader>n?", "<cmd>checkhealth easy-dotnet<cr>", desc = "Health check" },
      { "<C-p>", dn("run profile default"), desc = "Run default profile" },
      -- <Space>5 / Ctrl+F5: run without debugging (Visual Studio's Ctrl+F5)
      { "<leader>5", dn("run default"), desc = "Run without debugging" },
      { "<C-F5>", dn("run default"), desc = "Run without debugging" },
      { "<leader>6", dn("build default"), desc = "Build startup project" },
      { "<leader>7", dn("test default"), desc = "Test startup project" },
    },
  },

  -- ── Debugger (F5 / F9 / F10 / F11 like Visual Studio & Rider) ──────
  {
    "mfussenegger/nvim-dap",
    lazy = true,
    dependencies = {
      { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
      { "theHamsta/nvim-dap-virtual-text", opts = { virt_text_pos = "eol" } },
    },
    keys = {
      -- F5: continue if a debug session is running, otherwise debug the startup project
      { "<F5>", function()
          local dap = require("dap")
          if dap.session() then return dap.continue() end
          if vim.fn.exists(":Dotnet") == 2 then return vim.cmd("Dotnet debug default") end
          dap.continue()
        end, desc = "Debug (start / continue)" },
      { "<S-F5>", function() require("dap").terminate() end, desc = "Debug: stop" },
      { "<F17>", function() require("dap").terminate() end, desc = "which_key_ignore" },
      { "<leader>dR", function() require("dap").restart() end, desc = "Debug: restart" },   -- (Ctrl+Shift+F5 is kitty's reload)
      { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
      { "<F10>", function() require("dap").step_over() end, desc = "Step over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Step into" },
      { "<S-F11>", function() require("dap").step_out() end, desc = "Step out" },
      { "<F23>", function() require("dap").step_out() end, desc = "which_key_ignore" },
      { "<leader>db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint (F9)" },
      { "<leader>dB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
      { "<leader>dl", function() require("dap").set_breakpoint(nil, nil, vim.fn.input("Log message: ")) end, desc = "Logpoint" },
      { "<leader>dc", function() require("dap").run_to_cursor() end, desc = "Run to cursor" },
      { "<leader>dr", function() require("dap").repl.toggle() end, desc = "Debug console (REPL)" },
      { "<leader>du", function() require("dapui").toggle() end, desc = "Debugger windows" },
      { "<leader>de", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Evaluate expression" },
      { "<leader>dX", function() require("dap").clear_breakpoints() end, desc = "Clear all breakpoints" },
      { "<leader>dk", function() require("dap").up() end, desc = "Stack frame up" },
      { "<leader>dj", function() require("dap").down() end, desc = "Stack frame down" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      -- Rider-ish gutter icons in Catppuccin colours
      local sign = vim.fn.sign_define
      vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#f38ba8" })
      vim.api.nvim_set_hl(0, "DapLogPoint", { fg = "#89b4fa" })
      vim.api.nvim_set_hl(0, "DapStopped", { fg = "#a6e3a1" })
      vim.api.nvim_set_hl(0, "DapStoppedLine", { bg = "#2d3f3a" })
      sign("DapBreakpoint", { text = "\u{f111}", texthl = "DapBreakpoint" })
      sign("DapBreakpointCondition", { text = "\u{f059}", texthl = "DapBreakpoint" })
      sign("DapBreakpointRejected", { text = "\u{f05e}", texthl = "DapBreakpoint" })
      sign("DapLogPoint", { text = "\u{f075}", texthl = "DapLogPoint" })
      sign("DapStopped", { text = "\u{f061}", texthl = "DapStopped", linehl = "DapStoppedLine" })

      -- run console apps in a kitty window when externalTerminal is chosen
      dap.defaults.fallback.external_terminal = { command = "kitty", args = { "--hold" } }

      dapui.setup({
        floating = { border = "rounded" },
        layouts = {
          { position = "left", size = 44, elements = {
              { id = "scopes", size = 0.40 }, { id = "watches", size = 0.20 },
              { id = "stacks", size = 0.25 }, { id = "breakpoints", size = 0.15 } } },
          { position = "bottom", size = 12, elements = {
              { id = "console", size = 0.5 }, { id = "repl", size = 0.3 },
              { id = "easy-dotnet_cpu", size = 0.1 }, { id = "easy-dotnet_mem", size = 0.1 } } },
        },
      })
      dap.listeners.after.event_initialized["kwk_dapui"] = function() dapui.open() end
      dap.listeners.before.event_terminated["kwk_dapui"] = function() dapui.close() end
      dap.listeners.before.event_exited["kwk_dapui"] = function() dapui.close() end
    end,
  },

  -- ── HTTP client for .http files (Rider's HTTP Client) ──────────────
  {
    "mistweaverco/kulala.nvim",
    ft = { "http", "rest" },
    opts = { global_keymaps = false, ui = { display_mode = "split", default_view = "body" } },
    keys = {
      { "<leader>rs", function() require("kulala").run() end, desc = "Send request", ft = "http" },
      { "<leader>ra", function() require("kulala").run_all() end, desc = "Send all requests", ft = "http" },
      { "<leader>re", function() require("kulala").set_selected_env() end, desc = "Select environment", ft = "http" },
      { "<leader>rr", function() require("kulala").replay() end, desc = "Replay last request" },
      { "<leader>rt", function() require("kulala").toggle_view() end, desc = "Toggle body / headers", ft = "http" },
    },
  },
}
