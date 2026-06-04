local M = {}

-- Match a fenced-code delimiter line, e.g. "```mermaid" or "```".
-- Returns the info string (language) if it is an opening delimiter, or "" .
local function fence_lang(line)
  local fence, info = line:match("^%s*(```+)%s*(.*)$")
  if not fence then
    return nil
  end
  return info:match("^(%S*)") or ""
end

--- Find the fenced ```mermaid block containing `cursor_row`.
--- @param lines string[] buffer lines (1-indexed)
--- @param cursor_row integer 1-indexed cursor line
--- @return table|nil { source = string[], srow = integer, erow = integer }
function M.find_block(lines, cursor_row)
  local i = 1
  while i <= #lines do
    local lang = fence_lang(lines[i])
    if lang ~= nil then
      local srow = i
      -- find the closing fence
      local j = i + 1
      while j <= #lines and fence_lang(lines[j]) == nil do
        j = j + 1
      end
      local erow = j -- closing fence line (or #lines+1 if unterminated)
      if lang == "mermaid" and cursor_row >= srow and cursor_row <= erow then
        local source = {}
        for k = srow + 1, erow - 1 do
          source[#source + 1] = lines[k]
        end
        return { source = source, srow = srow, erow = erow }
      end
      i = erow + 1
    else
      i = i + 1
    end
  end
  return nil
end

return M
