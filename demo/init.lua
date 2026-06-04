-- Minimal, self-contained config used only for recording the demo GIF.
-- Run from the project root: vhs demo/demo.tape
local this = debug.getinfo(1, "S").source:sub(2)
local root = vim.fn.fnamemodify(this, ":p:h:h") -- project root (parent of demo/)
vim.opt.rtp:prepend(root)

vim.o.termguicolors = true
vim.o.number = false
vim.o.ruler = false
vim.o.showmode = false
vim.o.laststatus = 0
vim.cmd.colorscheme("habamax")

require("mermaid-hover").setup({
  -- mermaid-ascii is usually in $(go env GOPATH)/bin; fall back to PATH.
  cmd = vim.fn.executable("mermaid-ascii") == 1 and "mermaid-ascii"
    or vim.fn.expand("~/go/bin/mermaid-ascii"),
})
