local dap = require("dap")
local dapui = require("dapui")

-- Setup DAP UI
dapui.setup()

-- Virtual text setup
require("nvim-dap-virtual-text").setup()

-- Auto-open/close DAP UI
dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

-- C++ configuration (adjust paths to your setup)
dap.adapters.cppdbg = {
  id = "cppdbg",
  type = "executable",
  command = vim.fn.stdpath("data") .. "/mason/bin/OpenDebugAD7",  -- Installed via Mason
}

dap.configurations.cpp = {
  {
    name = "Launch Unreal Editor (Debug)",
    type = "cppdbg",
    request = "launch",
    program = "C:/Program Files/Epic Games/UE_5.3/Engine/Binaries/Win64/UnrealEditor-Win64-DebugGame.exe",
    args = { vim.fn.glob("*.uproject") },
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    setupCommands = {
      {
        text = "-enable-pretty-printing",
        description = "enable pretty printing",
        ignoreFailures = false,
      },
    },
  },
  {
    name = "Attach to Process",
    type = "cppdbg",
    request = "attach",
    processId = require("dap.utils").pick_process,
    cwd = "${workspaceFolder}",
  },
}

-- Same configuration for C
dap.configurations.c = dap.configurations.cpp

-- Keymaps
local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

keymap("n", "<leader>db", dap.toggle_breakpoint, vim.tbl_extend("force", opts, { desc = "Toggle breakpoint" }))
keymap("n", "<leader>dc", dap.continue, vim.tbl_extend("force", opts, { desc = "Continue/Start debugging" }))
keymap("n", "<leader>di", dap.step_into, vim.tbl_extend("force", opts, { desc = "Step into" }))
keymap("n", "<leader>do", dap.step_over, vim.tbl_extend("force", opts, { desc = "Step over" }))
keymap("n", "<leader>dO", dap.step_out, vim.tbl_extend("force", opts, { desc = "Step out" }))
keymap("n", "<leader>dr", dap.repl.open, vim.tbl_extend("force", opts, { desc = "Open REPL" }))
keymap("n", "<leader>dl", dap.run_last, vim.tbl_extend("force", opts, { desc = "Run last" }))
keymap("n", "<leader>dt", dapui.toggle, vim.tbl_extend("force", opts, { desc = "Toggle DAP UI" }))
keymap("n", "<leader>dx", dap.terminate, vim.tbl_extend("force", opts, { desc = "Terminate debugging" }))
