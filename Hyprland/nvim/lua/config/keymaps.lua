local map = vim.keymap.set

------------------------------------------------------------------ your movement keys
-- i = up, j = left, k = down, l = right
map({ "n", "x" }, "k", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
map({ "n", "x" }, "i", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })
map({ "n", "x" }, "j", "h", { desc = "Left" })
map("o", "j", "h")
map("o", "k", "j")
map("o", "i", "k")
map("n", "a", "i", { desc = "Insert" })
-- "inside" text objects are on h (chw, dh( ): see lua/plugins/cpp-ide.lua

-- Neovim/LazyVim defaults starting with "i" would make "i" (up) lag
for _, m in ipairs({ { "x", "in" }, { "o", "in" }, { "x", "ih" }, { "o", "ih" } }) do
  pcall(vim.keymap.del, m[1], m[2])
end

------------------------------------------------------------------ your LSP keys
-- gd, gr and K already work in LazyVim
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename" })
map("n", "]g", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next error" })
map("n", "[g", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous error" })

------------------------------------------------------------------ QtCreator keys
local ide = require("cpp_ide")
local function dap() return require("dap") end

-- Terminals report Shift/Ctrl + F-keys under two different names, so map both
local function key(names, fn, desc)
  for _, name in ipairs(names) do
    map({ "n", "i" }, name, function()
      vim.cmd("stopinsert")
      fn()
    end, { desc = desc })
  end
end

key({ "<C-b>" }, ide.build, "Build")
key({ "<C-r>" }, ide.run, "Run")
key({ "<F5>" }, ide.debug, "Debug / Continue")
key({ "<S-F5>", "<F17>" }, function() dap().terminate() end, "Stop debugging")
key({ "<C-S-F5>", "<F41>" }, function() dap().restart() end, "Restart debugging")
key({ "<F9>" }, function() dap().toggle_breakpoint() end, "Toggle breakpoint")
key({ "<C-F9>", "<F33>" }, function()
  dap().set_breakpoint(vim.fn.input("Break when: "))
end, "Conditional breakpoint")
key({ "<F10>" }, function() dap().step_over() end, "Step over")
key({ "<F11>" }, function() dap().step_into() end, "Step into")
key({ "<S-F11>", "<F23>" }, function() dap().step_out() end, "Step out")
key({ "<C-F10>", "<F34>" }, function() dap().run_to_cursor() end, "Run to cursor line")
key({ "<F4>" }, function() vim.cmd("LspClangdSwitchSourceHeader") end, "Switch header/source")

-- Ctrl+R is now Run, so redo moves to U
map("n", "U", "<C-r>", { desc = "Redo" })

-- Plain Vim text objects on h (word, WORD, sentence, paragraph, block).
-- Without these, mini.ai would read "hw" as "move left, then w".
for _, obj in ipairs({ "w", "W", "s", "p", "B" }) do
  map({ "o", "x" }, "h" .. obj, "i" .. obj, { desc = "Inside " .. obj })
end
