local mh = require("mermaid-hover")

describe("mermaid-hover.hover", function()
  it("renders the mermaid block under the cursor into a float", function()
    local fake = function(_, _, on_exit)
      on_exit({ code = 0, stdout = "RENDERED-A\n", stderr = "" })
    end
    mh.setup({ system = fake, keymap = "" })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "# t", "```mermaid", "graph TD", "A-->B", "```",
    })
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 3, 0 }) -- inside the block

    mh.hover()
    vim.wait(200, function() return false end) -- pump the loop for the scheduled callback

    local found
    for _, w in ipairs(vim.api.nvim_list_wins()) do
      local l = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(w), 0, -1, false)
      if l[1] == "RENDERED-A" then
        found = w
      end
    end
    assert.is_truthy(found)
  end)

  it("does not open a float when the cursor is outside a mermaid block", function()
    mh.setup({ system = function() error("should not be called") end, keymap = "" })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "just prose", "more prose" })
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 1, 0 })

    local before = #vim.api.nvim_list_wins()
    mh.hover()
    vim.wait(50, function() return false end)
    assert.are.equal(before, #vim.api.nvim_list_wins())
  end)
end)
