return {
  {
    "mfussenegger/nvim-dap",
    dependencies = {
      "rcarriga/nvim-dap-ui",
      "nvim-neotest/nvim-nio",
      "theHamsta/nvim-dap-virtual-text",
    },
    config = function()
      local dap = require("dap")
      local dapui = require("dapui")

      require("nvim-dap-virtual-text").setup({})
      dapui.setup()

      -- JS Debug Adapter Setup (Mason)
      dap.adapters["pwa-node"] = {
        type = "server",
        host = "localhost",
        port = "${port}",
        executable = {
          command = "node",
          args = {
            vim.fn.stdpath("data") .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js",
            "${port}",
          },
        },
      }

      -- Language Configs
      for _, language in ipairs({ "typescript", "javascript" }) do
        dap.configurations[language] = {
          {
            type = "pwa-node",
            request = "launch",
            name = "Launch file",
            program = "${file}",
            cwd = "${workspaceFolder}",
          },
        }
      end

      -- EXISTING KEYMAPS
      vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint)
      vim.keymap.set("n", "<leader>gb", dap.run_to_cursor)
      vim.keymap.set("n", "<leader>?", function()
        dapui.eval(nil, { enter = true, context = "repl", width = 40, height = 10 })
      end)

      -- NEW STEPPING KEYMAPS
      vim.keymap.set("n", "<leader>c", dap.continue, { desc = "Debug: Continue / Start" })
      vim.keymap.set("n", "<leader>i", dap.step_into, { desc = "Debug: Step Into" })
      vim.keymap.set("n", "<leader>o", dap.step_over, { desc = "Debug: Step Over" })
      vim.keymap.set("n", "<leader>u", dap.step_out, { desc = "Debug: Step Out" })

      -- UI Automation
      dap.listeners.after.event_initialized["dapui_config"] = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated["dapui_config"] = function()
        dapui.close()
      end
      dap.listeners.before.event_exited["dapui_config"] = function()
        dapui.close()
      end
    end,
  },
}
