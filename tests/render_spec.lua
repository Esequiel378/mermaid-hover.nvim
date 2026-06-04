local render = require("mermaid-hover.render")

describe("render.run", function()
  it("returns ok with the ascii lines on exit code 0", function()
    local captured
    local fake_system = function(cmd, opts, on_exit)
      captured = { cmd = cmd, opts = opts }
      on_exit({ code = 0, stdout = "+---+\n| A |\n+---+\n", stderr = "" })
    end

    local result
    render.run(
      { "graph TD", "A" },
      { cmd = "mermaid-ascii", args = {}, system = fake_system },
      function(r) result = r end
    )

    assert.is_true(result.ok)
    assert.are.same({ "+---+", "| A |", "+---+" }, result.lines)
    assert.are.equal("graph TD\nA", captured.opts.stdin) -- source forwarded on stdin
    assert.are.equal("mermaid-ascii", captured.cmd[1]) -- configured binary
  end)

  it("returns not-ok with stderr on a non-zero exit", function()
    local fake_system = function(_, _, on_exit)
      on_exit({ code = 1, stdout = "", stderr = "parse error: unexpected token" })
    end

    local result
    render.run({ "bogus" }, { cmd = "mermaid-ascii", system = fake_system }, function(r)
      result = r
    end)

    assert.is_false(result.ok)
    assert.are.equal("parse error: unexpected token", result.err)
  end)

  it("returns a friendly error when the binary cannot be spawned", function()
    local fake_system = function()
      error("ENOENT: no such file or directory")
    end

    local result
    render.run({ "graph TD" }, { cmd = "mermaid-ascii", system = fake_system }, function(r)
      result = r
    end)

    assert.is_false(result.ok)
    assert.is_truthy(result.err:match("mermaid%-ascii")) -- names the missing tool
  end)

  it("renders a real flowchart end-to-end (needs mermaid-ascii on PATH)", function()
    if vim.fn.executable("mermaid-ascii") == 0 then
      pending("mermaid-ascii not installed; skipping integration test")
      return
    end

    local result
    render.run({ "graph TD", "Alpha --> Beta" }, { cmd = "mermaid-ascii", args = {} }, function(r)
      result = r
    end)
    vim.wait(5000, function() return result ~= nil end)

    assert.is_true(result.ok)
    local joined = table.concat(result.lines, "\n")
    assert.is_truthy(joined:match("Alpha"))
    assert.is_truthy(joined:match("Beta"))
  end)
end)
