local detect = require("mermaid-hover.detect")
local render = require("mermaid-hover.render")
local window = require("mermaid-hover.window")

local M = {}

local opts = vim.deepcopy(require("mermaid-hover.config"))

--- Configure the plugin: merge user options, register :MermaidHover and the
--- buffer-local keymap on the configured filetypes.
--- @param user table|nil
function M.setup(user)
  opts = vim.tbl_deep_extend("force", vim.deepcopy(require("mermaid-hover.config")), user or {})

  vim.api.nvim_create_user_command("MermaidHover", function()
    M.hover()
  end, { desc = "Render the mermaid block under the cursor as ASCII" })

  if opts.keymap and opts.keymap ~= "" then
    local group = vim.api.nvim_create_augroup("MermaidHoverSetup", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      pattern = opts.filetypes,
      callback = function(ev)
        vim.keymap.set("n", opts.keymap, M.hover, {
          buffer = ev.buf,
          desc = "Mermaid hover (ASCII render)",
        })
      end,
    })
  end
end

--- Detect the mermaid block under the cursor, render it, and show the result
--- in a floating window. Notifies (without erroring) when there is nothing to do.
function M.hover()
  local bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local row = vim.api.nvim_win_get_cursor(0)[1]

  local block = detect.find_block(lines, row)
  if not block then
    vim.notify("mermaid-hover: cursor is not inside a ```mermaid block", vim.log.levels.INFO)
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
