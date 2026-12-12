-- QtCreator-like Build / Run / Debug for CMake projects and single files
local M = {}
local chosen = {} -- remembered executable per project
local busy = false

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "C++" })
end

-- Topmost folder above the current file (or the working dir) with a CMakeLists.txt
local function cmake_root(start)
  local found
  for dir in vim.fs.parents(start .. "/x") do
    if vim.uv.fs_stat(dir .. "/CMakeLists.txt") then found = dir end
  end
  return found
end

local function context()
  local file = vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) or ""
  local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
  local root = cmake_root(dir)
  if root then return { root = root } end
  local ext = vim.fn.fnamemodify(file, ":e")
  -- a .cpp file outside any CMake project is built on its own
  if vim.tbl_contains({ "cpp", "cc", "cxx" }, ext) then return { file = file } end
  -- not a C++ file (file tree, terminal, ...): fall back to the project in the working dir
  root = cmake_root(vim.fn.getcwd())
  if root then return { root = root } end
  notify("No CMakeLists.txt found, and this is not a .cpp file", vim.log.levels.WARN)
end

-- Run commands one after another; compiler errors go to the quickfix list
local function chain(cmds, cwd, done)
  local output = {}
  local function step(i)
    if not cmds[i] then
      busy = false
      vim.fn.setqflist({}, "r", { title = "Build", lines = output })
      vim.cmd("cclose")
      return done()
    end
    vim.system(cmds[i], { cwd = cwd, text = true }, vim.schedule_wrap(function(r)
      vim.list_extend(output, vim.split((r.stdout or "") .. (r.stderr or ""), "\n"))
      if r.code == 0 then return step(i + 1) end
      busy = false
      vim.fn.setqflist({}, "r", { title = "Build", lines = output })
      vim.cmd("botright copen")
      notify("Build failed", vim.log.levels.ERROR)
    end))
  end
  busy = true
  step(1)
end

-- Ask CMake which executables the project has (its "file API")
local function targets(build)
  local reply = build .. "/.cmake/api/v1/reply/"
  local function read(path) return vim.json.decode(table.concat(vim.fn.readfile(path), "\n")) end
  local indexes = vim.fn.glob(reply .. "index-*.json", false, true)
  if #indexes == 0 then return {} end
  local index = read(indexes[#indexes])
  local model
  for _, obj in ipairs(index.objects) do
    if obj.kind == "codemodel" then model = read(reply .. obj.jsonFile) end
  end
  local list = {}
  for _, t in ipairs(model.configurations[1].targets) do
    local info = read(reply .. t.jsonFile)
    if info.type == "EXECUTABLE" then
      local path = info.artifacts[1].path
      if path:sub(1, 1) ~= "/" then path = build .. "/" .. path end
      table.insert(list, { name = info.name, path = path })
    end
  end
  return list
end

-- Build, then call then_(executable_path, working_dir)
local function build_then(then_)
  if busy then return notify("A build is already running") end
  local ctx = context()
  if not ctx then return end
  vim.cmd("silent! wall")
  notify("Building...")

  if ctx.file then
    local exe = vim.fn.fnamemodify(ctx.file, ":r") -- binary next to the source
    local cmd = { "g++", "-std=c++17", "-g", "-O0", "-Wall", "-Wextra", ctx.file, "-o", exe }
    return chain({ cmd }, vim.fs.dirname(ctx.file), function()
      then_(exe, vim.fs.dirname(ctx.file))
    end)
  end

  local build = ctx.root .. "/build"
  local query = build .. "/.cmake/api/v1/query"
  vim.fn.mkdir(query, "p")
  vim.fn.writefile({}, query .. "/codemodel-v2")
  local first_time = not vim.uv.fs_stat(build .. "/compile_commands.json")

  chain({
    { "cmake", "-S", ctx.root, "-B", build, "-DCMAKE_BUILD_TYPE=Debug", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" },
    { "cmake", "--build", build, "--parallel" },
  }, ctx.root, function()
    if first_time then -- let clangd pick up the new include paths
      vim.lsp.enable("clangd", false)
      vim.defer_fn(function() vim.lsp.enable("clangd") end, 500)
    end
    local list = targets(build)
    if #list == 0 then return notify("Built, but the project has no executable") end
    local function use(t)
      if not t then return end
      chosen[ctx.root] = t.name
      then_(t.path, vim.fs.dirname(t.path))
    end
    for _, t in ipairs(list) do
      if t.name == chosen[ctx.root] then return use(t) end
    end
    if #list == 1 then return use(list[1]) end
    vim.ui.select(list, { prompt = "Which program?", format_item = function(t) return t.name end }, use)
  end)
end

function M.build()
  build_then(function() notify("Build finished") end)
end

function M.run()
  build_then(function(exe, cwd)
    local script = '"$1"; code=$?; echo; read -rp "[exit code $code] Press Enter to close"'
    vim.system({ "kitty", "-e", "bash", "-c", script, "bash", exe }, { cwd = cwd, detach = true })
  end)
end

function M.debug()
  local dap = require("dap")
  if dap.session() then return dap.continue() end
  build_then(function(exe, cwd)
    dap.run({
      name = "Debug " .. vim.fs.basename(exe),
      type = "codelldb",
      request = "launch",
      program = exe,
      cwd = cwd,
      terminal = "external",
      stopOnEntry = false,
    })
  end)
end

return M
