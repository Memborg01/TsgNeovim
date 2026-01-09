local M = {}

-- Path configuration (adjust to your setup)
local unreal_project_root = vim.fn.getcwd()
local unreal_engine_path = "C:/Program Files/Epic Games/UE_5.5"  -- Adjust to your UE installation

-- Generate Unreal Engine project files
function M.generate_project_files()
  local uproject_file = vim.fn.glob(unreal_project_root .. "/*.uproject")
  if uproject_file == "" then
    print("No .uproject file found in current directory")
    return
  end

  local cmd = string.format(
    '"%s/Engine/Build/BatchFiles/Build.bat" -projectfiles -project="%s" -game -engine',
    unreal_engine_path,
    uproject_file
  )

  vim.fn.jobstart(cmd, {
    on_exit = function(_, exit_code)
      if exit_code == 0 then
        print("Project files generated successfully")
      else
        print("Failed to generate project files")
      end
    end,
  })
end

-- Build Unreal project
function M.build_project(config)
  config = config or "Development"
  local uproject_file = vim.fn.glob(unreal_project_root .. "/*.uproject")
  local project_name = vim.fn.fnamemodify(uproject_file, ":t:r")

  local cmd = string.format(
    '"%s/Engine/Build/BatchFiles/Build.bat" %sEditor Win64 %s -Project="%s"',
    unreal_engine_path,
    project_name,
    config,
    uproject_file
  )

  vim.fn.jobstart(cmd, {
    on_stdout = function(_, data)
      if data then
        print(table.concat(data, "\n"))
      end
    end,
    on_exit = function(_, exit_code)
      if exit_code == 0 then
        print("Build completed successfully")
      else
        print("Build failed with exit code: " .. exit_code)
      end
    end,
  })
end

-- Launch Unreal Editor
function M.launch_editor()
  local uproject_file = vim.fn.glob(unreal_project_root .. "/*.uproject")
  if uproject_file == "" then
    print("No .uproject file found")
    return
  end

  local cmd = string.format('"%s/Engine/Binaries/Win64/UnrealEditor.exe" "%s"', unreal_engine_path, uproject_file)
  vim.fn.jobstart(cmd, { detach = true })
  print("Launching Unreal Editor...")
end

-- Cook content for specific platform
function M.cook_content(platform)
  platform = platform or "Windows"
  local uproject_file = vim.fn.glob(unreal_project_root .. "/*.uproject")
  local project_name = vim.fn.fnamemodify(uproject_file, ":t:r")

  local cmd = string.format(
    '"%s/Engine/Binaries/Win64/UnrealEditor-Cmd.exe" "%s" -run=cook -targetplatform=%s',
    unreal_engine_path,
    uproject_file,
    platform
  )

  vim.fn.jobstart(cmd, {
    on_exit = function(_, exit_code)
      if exit_code == 0 then
        print("Content cooked successfully for " .. platform)
      else
        print("Cooking failed")
      end
    end,
  })
end

-- Setup keymaps for Unreal workflows
function M.setup_keymaps()
  local keymap = vim.keymap.set
  local opts = { noremap = true, silent = true }

  keymap("n", "<leader>ug", M.generate_project_files, vim.tbl_extend("force", opts, { desc = "Generate UE project files" }))
  keymap("n", "<leader>ub", function() M.build_project("Development") end, vim.tbl_extend("force", opts, { desc = "Build UE project (Development)" }))
  keymap("n", "<leader>uB", function() M.build_project("DebugGame") end, vim.tbl_extend("force", opts, { desc = "Build UE project (DebugGame)" }))
  keymap("n", "<leader>ul", M.launch_editor, vim.tbl_extend("force", opts, { desc = "Launch UE Editor" }))
  keymap("n", "<leader>uc", function() M.cook_content("Windows") end, vim.tbl_extend("force", opts, { desc = "Cook content (Windows)" }))
end

-- Initialize
M.setup_keymaps()

return M
