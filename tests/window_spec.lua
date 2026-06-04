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
end)
