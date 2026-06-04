-- Default configuration. Override any field via require("mermaid-hover").setup{}.
return {
  cmd = "mermaid-ascii", -- the rendering binary (must be on PATH)
  args = {}, -- extra CLI flags, e.g. { "--ascii" } for plain ASCII, { "-x", "8" }
  keymap = "K", -- buffer-local trigger; set to "" to disable
  filetypes = { "markdown" }, -- where the keymap is attached
  border = "rounded", -- floating window border (see nvim_open_win)
  winblend = 0, -- float transparency; 0 = opaque so diagrams stay legible
  max_width = 120, -- clamp the float width
  max_height = 40, -- clamp the float height
  lsp_fallback = true, -- when not in a mermaid block, fall through to LSP hover (preserves K)
  -- system = nil      -- injectable spawn function (vim.system); used by tests
  -- lsp_hover = nil   -- injectable hover fn; defaults to vim.lsp.buf.hover
}
