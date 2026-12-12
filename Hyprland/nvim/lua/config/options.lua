-- Ported from your .vimrc
local opt = vim.opt
opt.number = true
opt.relativenumber = false
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.signcolumn = "yes"
opt.updatetime = 300
opt.clipboard = "unnamedplus"
opt.undofile = true
opt.backup = true
opt.backupdir = vim.fn.stdpath("state") .. "/backup//" -- keeps backup files out of your projects
vim.fn.mkdir(vim.fn.stdpath("state") .. "/backup", "p")
