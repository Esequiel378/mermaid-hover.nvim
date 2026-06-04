local detect = require("mermaid-hover.detect")

describe("detect.find_block", function()
  it("returns the inner source when the cursor is inside a ```mermaid fence", function()
    local lines = {
      "# Title",
      "",
      "```mermaid",
      "graph TD",
      "  A --> B",
      "```",
      "",
      "text after",
    }
    -- cursor on the `A --> B` line (row 5, 1-indexed)
    local block = detect.find_block(lines, 5)

    assert.are.same({ "graph TD", "  A --> B" }, block.source)
  end)

  it("returns nil when the cursor is outside any fence", function()
    local lines = {
      "# Title",
      "",
      "```mermaid",
      "graph TD",
      "```",
      "",
      "prose here",
    }
    assert.is_nil(detect.find_block(lines, 7)) -- on "prose here"
  end)

  it("returns nil when the cursor is inside a non-mermaid fence", function()
    local lines = {
      "```bash",
      "echo hi",
      "```",
    }
    assert.is_nil(detect.find_block(lines, 2)) -- inside the bash block
  end)

  it("returns the block containing the cursor when there are several", function()
    local lines = {
      "```mermaid",
      "graph TD",
      "  A --> B",
      "```",
      "",
      "```mermaid",
      "sequenceDiagram",
      "  X->>Y: hi",
      "```",
    }
    local block = detect.find_block(lines, 8) -- inside the second block
    assert.are.same({ "sequenceDiagram", "  X->>Y: hi" }, block.source)
  end)

  it("matches when the cursor rests on the opening or closing fence line", function()
    local lines = {
      "```mermaid",
      "graph TD",
      "```",
    }
    assert.are.same({ "graph TD" }, detect.find_block(lines, 1).source) -- opening fence
    assert.are.same({ "graph TD" }, detect.find_block(lines, 3).source) -- closing fence
  end)
end)
