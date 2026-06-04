local M = {}

-- Widest line by display width, so box-drawing output isn't clipped.
local function content_width(lines)
  local w = 1
  for _, l in ipairs(lines) do
    w = math.max(w, vim.fn.strdisplaywidth(l))
  end
  return w
end

--- Open a non-focusable scratch float at the cursor showing `lines`.
--- Closes itself on the next cursor move or when the source buffer is left.
--- @param lines string[]
--- @param cfg table { border?: string|table, max_width?: integer, max_height?: integer }
--- @return table { win: integer, buf: integer }
function M.open(lines, cfg)
  cfg = cfg or {}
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

  -- Auto-close on the next cursor move or buffer leave in the source window.
  local group = vim.api.nvim_create_augroup("MermaidHoverClose", { clear = false })
  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave", "InsertEnter" }, {
    group = group,
    once = true,
    callback = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
    end,
  })

  return { win = win, buf = buf }
end

return M
