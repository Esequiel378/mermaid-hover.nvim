local window = require("mermaid-hover.window")

describe("window.open", function()
  it("opens a scratch float containing exactly the given lines", function()
    local lines = { "+---+", "| A |", "+---+" }
    local res = window.open(lines, { border = "rounded", max_width = 80, max_height = 20 })

    assert.is_true(vim.api.nvim_win_is_valid(res.win))
    assert.are.equal(res.buf, vim.api.nvim_win_get_buf(res.win))
    assert.are.same(lines, vim.api.nvim_buf_get_lines(res.buf, 0, -1, false))
    assert.are.equal("nofile", vim.api.nvim_get_option_value("buftype", { buf = res.buf }))

    vim.api.nvim_win_close(res.win, true)
  end)

  it("forces an opaque float regardless of the global winblend", function()
    vim.o.winblend = 10 -- simulate a config that blends all windows
    local res = window.open({ "x" }, {})
    assert.are.equal(0, vim.api.nvim_get_option_value("winblend", { win = res.win }))
    vim.api.nvim_win_close(res.win, true)
    vim.o.winblend = 0
  end)

  it("disables wrap so wide diagrams are not garbled", function()
    vim.o.wrap = true -- global default; box-drawing must not wrap
    local res = window.open({ string.rep("x", 200) }, { max_width = 40 })
    assert.is_false(vim.api.nvim_get_option_value("wrap", { win = res.win }))
    vim.api.nvim_win_close(res.win, true)
  end)

  it("focus() enters the float and stops it auto-closing", function()
    local res = window.open({ "line one", "line two" }, {})
    assert.is_true(window.is_open())

    assert.is_true(window.focus())
    assert.are.equal(res.win, vim.api.nvim_get_current_win())

    -- a cursor move would dismiss the peek; once focused it must persist
    vim.api.nvim_exec_autocmds("CursorMoved", {})
    assert.is_true(vim.api.nvim_win_is_valid(res.win))

    window.close()
    assert.is_false(window.is_open())
  end)

  it("focus() returns false when no float is open", function()
    window.close()
    assert.is_false(window.focus())
  end)
end)
