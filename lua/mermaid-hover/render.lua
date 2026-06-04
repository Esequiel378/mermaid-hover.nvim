local M = {}

-- Normalize subprocess stdout into a list of lines, dropping a single
-- trailing newline but preserving any internal blank lines.
local function to_lines(s)
  s = (s or ""):gsub("\r\n", "\n"):gsub("\n$", "")
  return vim.split(s, "\n", { plain = true })
end

--- Render mermaid `source` to ascii by piping it through the configured binary.
--- Asynchronous: `on_done` is called with a result table.
--- @param source string[] mermaid source lines
--- @param cfg table { cmd = string, args = string[], system = fun? }
--- @param on_done fun(result: { ok: boolean, lines?: string[], err?: string })
function M.run(source, cfg, on_done)
  local system = cfg.system or vim.system
  local cmd = { cfg.cmd }
  for _, a in ipairs(cfg.args or {}) do
    cmd[#cmd + 1] = a
  end

  local ok, spawn_err = pcall(system, cmd, { stdin = table.concat(source, "\n"), text = true }, function(obj)
    if obj.code == 0 then
      on_done({ ok = true, lines = to_lines(obj.stdout) })
    else
      local err = (obj.stderr and obj.stderr ~= "") and obj.stderr
        or ("mermaid-ascii exited with code " .. tostring(obj.code))
      on_done({ ok = false, err = err })
    end
  end)

  if not ok then
    on_done({
      ok = false,
      err = ("could not run '%s' (%s) — is mermaid-ascii installed and on your PATH?")
        :format(cfg.cmd, tostring(spawn_err)),
    })
  end
end

return M
