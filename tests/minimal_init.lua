-- Minimal init for running the plenary busted test suite headless.
-- Adds this plugin and plenary.nvim to the runtimepath.
local this = debug.getinfo(1, "S").source:sub(2)
local root = vim.fn.fnamemodify(this, ":p:h:h") -- project root (parent of tests/)

vim.opt.rtp:prepend(root)

local plenary = vim.fn.stdpath("data") .. "/lazy/plenary.nvim"
vim.opt.rtp:prepend(plenary)
vim.cmd("runtime plugin/plenary.vim")
