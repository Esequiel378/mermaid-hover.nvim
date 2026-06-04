local detect = require("mermaid-hover.detect")
local render = require("mermaid-hover.render")
local window = require("mermaid-hover.window")

local M = {}

local opts = vim.deepcopy(require("mermaid-hover.config"))

--- Configure the plugin: merge user options, register :MermaidHover and the
--- buffer-local keymap on the configured filetypes.
--- @param user table|nil
-- Attach the buffer-local trigger keymap.
local function attach_keymap(buf)
  if not (opts.keymap and opts.keymap ~= "") then
    return
  end
  vim.keymap.set("n", opts.keymap, M.hover, {
    buffer = buf,
    desc = "Mermaid hover (ASCII render)",
  })
end

function M.setup(user)
  opts = vim.tbl_deep_extend("force", vim.deepcopy(require("mermaid-hover.config")), user or {})

  vim.api.nvim_create_user_command("MermaidHover", function()
    M.hover()
  end, { desc = "Render the mermaid block under the cursor as ASCII" })

  local group = vim.api.nvim_create_augroup("MermaidHoverSetup", { clear = true })

  -- Bind on FileType (covers buffers with no language server).
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = opts.filetypes,
    callback = function(ev)
      attach_keymap(ev.buf)
    end,
  })

  -- A language server attaching often buffer-maps the same key (e.g. K -> hover),
  -- clobbering ours. Re-assert on LspAttach, deferred so it runs *after* the
  -- server's own synchronous mapping. hover() falls back to LSP hover when the
  -- cursor isn't in a mermaid block, so this loses nothing.
  vim.api.nvim_create_autocmd("LspAttach", {
    group = group,
    callback = function(ev)
      if not vim.tbl_contains(opts.filetypes, vim.bo[ev.buf].filetype) then
        return
      end
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) then
          attach_keymap(ev.buf)
        end
      end)
    end,
  })
end

--- Detect the mermaid block under the cursor, render it, and show the result
--- in a floating window. Notifies (without erroring) when there is nothing to do.
function M.hover()
  -- Second press (KK): enter the open peek float so it can be scrolled/panned.
  if window.is_open() then
    window.focus()
    return
  end

  local bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local row = vim.api.nvim_win_get_cursor(0)[1]

  local block = detect.find_block(lines, row)
  if not block then
    if opts.lsp_fallback then
      (opts.lsp_hover or vim.lsp.buf.hover)()
    else
      vim.notify("mermaid-hover: cursor is not inside a ```mermaid block", vim.log.levels.INFO)
    end
    return
  end

  render.run(block.source, opts, function(result)
    vim.schedule(function()
      if result.ok then
        window.open(result.lines, opts)
      else
        vim.notify("mermaid-hover: " .. result.err, vim.log.levels.ERROR)
      end
    end)
  end)
end

return M
