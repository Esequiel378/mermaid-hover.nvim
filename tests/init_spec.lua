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
    mh.setup({
      system = function() error("should not be called") end,
      keymap = "",
      lsp_fallback = false,
    })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "just prose", "more prose" })
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 1, 0 })

    local before = #vim.api.nvim_list_wins()
    mh.hover()
    vim.wait(50, function() return false end)
    assert.are.equal(before, #vim.api.nvim_list_wins())
  end)

  it("falls back to LSP hover outside a mermaid block when enabled", function()
    local called = false
    mh.setup({
      keymap = "",
      lsp_fallback = true,
      lsp_hover = function() called = true end,
    })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "just prose" })
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 1, 0 })

    mh.hover()
    assert.is_true(called)
  end)

  it("keeps K bound to mermaid hover after an LSP buffer-maps K", function()
    local fake = function(_, _, on_exit)
      on_exit({ code = 0, stdout = "OURS\n", stderr = "" })
    end
    mh.setup({ keymap = "K", system = fake, lsp_fallback = false })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "```mermaid", "graph TD", "A-->B", "```",
    })
    vim.bo[buf].filetype = "markdown" -- fires our FileType bind
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 2, 0 }) -- inside the block

    -- Simulate the user's LSP config mapping K on attach (synchronous).
    _G.__lsp_called = false
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        vim.keymap.set("n", "K", function() _G.__lsp_called = true end, { buffer = ev.buf })
      end,
    })
    vim.api.nvim_exec_autocmds("LspAttach", { buffer = buf, data = { client_id = 1 } })
    vim.wait(100, function() return false end) -- let our scheduled re-bind run

    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("K", true, false, true), "x", false)
    vim.wait(300, function() return false end)

    assert.is_false(_G.__lsp_called) -- the LSP's K did not run
    local found = false
    for _, w in ipairs(vim.api.nvim_list_wins()) do
      local l = vim.api.nvim_buf_get_lines(vim.api.nvim_win_get_buf(w), 0, -1, false)
      if l[1] == "OURS" then
        found = true
      end
    end
    assert.is_true(found) -- our render won
  end)

  it("focuses the existing float on a second hover (KK) instead of re-rendering", function()
    local calls = 0
    local fake = function(_, _, on_exit)
      calls = calls + 1
      on_exit({ code = 0, stdout = "PEEK\n", stderr = "" })
    end
    mh.setup({ keymap = "", system = fake, lsp_fallback = false })

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "```mermaid", "graph TD", "A-->B", "```" })
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_win_set_cursor(0, { 2, 0 })

    local function count_floats()
      local n = 0
      for _, w in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_get_config(w).relative ~= "" then
          n = n + 1
        end
      end
      return n
    end

    mh.hover() -- first press: peek
    vim.wait(200, function() return false end)
    assert.are.equal(1, count_floats())

    mh.hover() -- second press: focus, do not render again
    vim.wait(100, function() return false end)
    assert.are.equal(1, count_floats()) -- no second float
    assert.are.equal(1, calls) -- render ran only once
    -- we are now inside the float (its config is relative, not "")
    assert.is_truthy(vim.api.nvim_win_get_config(vim.api.nvim_get_current_win()).relative ~= "")
  end)
end)
