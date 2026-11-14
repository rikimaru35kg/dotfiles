return {
  -- DAP UI + 依存プラグイン
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "mfussenegger/nvim-dap-python",
      "nvim-neotest/nvim-nio",
    },
    keys = {
      { "<F9>",  function() require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
      { "<F5>",  function() require("dap").continue() end, desc = "DAP Continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "DAP StepOver" },
      { "<F11>", function() require("dap").step_into() end, desc = "DAP StepInto" },
      { "<F12>", function() require("dap").step_out() end, desc = "DAP StepOut" },
      { "<F6>", function()
          require("dap").terminate()
          require("dap").disconnect()
          require("dapui").close()
        end, desc = "DAP Terminate"
      },
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      ---------------------------------------------------------
      -- ★ codelldb アダプタ設定
      ---------------------------------------------------------
      dap.adapters.codelldb = {
        type = "executable",
        command = "codelldb", -- PATH にある場合はこれでOK
      }

      ---------------------------------------------------------
      -- ★ C/C++ のデバッグ設定
      ---------------------------------------------------------
      dap.configurations.cpp = {
        {
          name = "Launch file",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
        },
      }
      dap.configurations.c = dap.configurations.cpp

      ---------------------------------------------------------
      -- ★ Python デバッガ（nvim-dap-python）
      ---------------------------------------------------------
      local function get_python_path()
        -- 1. プロジェクトの .venv を優先
        local cwd = vim.fn.getcwd()
        local venv_py = cwd .. (vim.fn.has("win32") == 1 and "\\.venv\\Scripts\\python.exe" or "/.venv/bin/python")
        if vim.fn.executable(venv_py) == 1 then
          return venv_py
        end
        -- 2. システムの python
        if vim.fn.executable("python") == 1 then
          return "python"
        end
        -- 3. システムの python3（Linux/macOS等で python コマンドがない場合のフォールバック）
        if vim.fn.executable("python3") == 1 then
          return "python3"
        end
        return "python"
      end

      local dap_python = require("dap-python")
      dap_python.setup(get_python_path())
      dap_python.resolve_python = get_python_path

      ---------------------------------------------------------
      -- ★ DAP UI の設定
      ---------------------------------------------------------
      dapui.setup()

      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end

      ---------------------------------------------------------
      -- ★ ブレークポイントの色・アイコンを見やすくする設定
      ---------------------------------------------------------
      -- 色を明るく上書き
      vim.api.nvim_set_hl(0, "DapBreakpoint", { fg = "#FF5555" })        -- 赤
      vim.api.nvim_set_hl(0, "DapBreakpointCondition", { fg = "#FFAA00" }) -- オレンジ
      vim.api.nvim_set_hl(0, "DapStopped", { fg = "#00FF00" })           -- 緑

      -- アイコンを VSCode 風に変更
      vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DapBreakpoint" })
      vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DapBreakpointCondition" })
      vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DapStopped" })
    end,
  },
}
