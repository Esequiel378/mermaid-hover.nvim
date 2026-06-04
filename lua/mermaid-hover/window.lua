local M = {}

-- The single active hover float (peek). Tracked so a second hover can focus it.
local state = { win = nil, buf = nil, augroup = nil }

-- Widest line by display width, so box-drawing output isn't clipped.
local function content_width(lines)
  local w = 1
  for _, l in ipairs(lines) do
    w = math.max(w, vim.fn.strdisplaywidth(l))
  end
  return w
end

--- @return boolean whether a hover float is currently open
function M.is_open()
  return state.win ~= nil and vim.api.nvim_win_is_valid(state.win)
end

--- Close the active hover float (if any) and clear its auto-close autocmds.
function M.close()
  if state.augroup then
    pcall(vim.api.nvim_del_augroup_by_id, state.augroup)
    state.augroup = nil
  end
  if M.is_open() then
    pcall(vim.api.nvim_win_close, state.win, true)
  end
  state.win, state.buf = nil, nil
end

--- Open a non-focusable scratch float at the cursor showing `lines`.
--- Closes itself on the next cursor move or when the source buffer is left.
--- @param lines string[]
--- @param cfg table { border?, winblend?, max_width?, max_height? }
--- @return table { win: integer, buf: integer }
function M.open(lines, cfg)
  cfg = cfg or {}
  M.close() -- replace any existing peek

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
  vim.api.nvim_set_option_value("filetype", "mermaid_ascii", { buf = buf })

  local width = math.min(content_width(lines), cfg.max_width or 120)
  local height = math.min(#lines, cfg.max_height or 40)

  local win = vim.api.nvim_open_win(buf, false, {
    relative = "cursor",
    row = 1,
    col = 0,
    width = width,
    height = height,
    style = "minimal",
    border = cfg.border or "rounded",
    focusable = false,
    noautocmd = true,
  })

  -- A diagram needs an opaque backdrop. Override any global 'winblend' so the
  -- buffer underneath doesn't bleed through the box-drawing whitespace.
  vim.api.nvim_set_option_value("winblend", cfg.winblend or 0, { win = win })
  -- Never wrap: box-drawing lines wider than the float must clip, not fold over
  -- themselves into overlapping garbage.
  vim.api.nvim_set_option_value("wrap", false, { win = win })

  state.win, state.buf = win, buf

  -- Auto-close the peek on the next cursor move / buffer leave. focus() cancels
  -- this group so the focused, scrollable view persists.
  state.augroup = vim.api.nvim_create_augroup("MermaidHoverClose", { clear = true })
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave", "InsertEnter" }, {
    group = state.augroup,
    once = true,
    callback = function()
      M.close()
    end,
  })

  return { win = win, buf = buf }
end

--- Enter the active peek float so it can be scrolled/panned. Cancels the
--- auto-close, makes the window focusable, and binds q/<Esc> to dismiss it.
--- @return boolean whether there was a float to focus
function M.focus()
  if not M.is_open() then
    return false
  end

  -- Stop the peek from auto-closing once we move into / scroll it.
  if state.augroup then
    pcall(vim.api.nvim_del_augroup_by_id, state.augroup)
    state.augroup = nil
  end

  pcall(vim.api.nvim_win_set_config, state.win, { focusable = true })
  vim.api.nvim_set_current_win(state.win)

  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, M.close, { buffer = state.buf, nowait = true, desc = "Close mermaid hover" })
  end

  return true
end

return M
