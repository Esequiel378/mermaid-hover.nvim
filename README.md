# nvim-mermaid (mermaid-hover)

Hover over a ```` ```mermaid ```` fenced block in Markdown and render it to ASCII
art in a floating window — powered by
[mermaid-ascii](https://github.com/AlexanderGrooff/mermaid-ascii).

```
┌───────┐     ┌──────┐
│ Start ├────►│ Done │
└───────┘     └──────┘
```

## Requirements

- Neovim ≥ 0.10 (uses `vim.system`)
- The `mermaid-ascii` binary on your `PATH`:

  ```sh
  go install github.com/AlexanderGrooff/mermaid-ascii@latest
  # ensure $(go env GOPATH)/bin is on your PATH
  ```

  Supports **flowchart** and **sequence** diagrams.

## Install (lazy.nvim)

```lua
{
  dir = "~/Projects/personal/nvim-mermaid", -- or a git URL once published
  ft = "markdown",
  config = function()
    require("mermaid-hover").setup()
  end,
}
```

## Usage

Put your cursor inside a ```` ```mermaid ```` block and press **`K`** (default).
A floating window shows the ASCII render; it closes on the next cursor move.

Press **`K` again** (`KK`) while the peek is open to **enter** the float — now it
is focusable so you can scroll/pan large diagrams that don't fit. Press **`q`** or
**`<Esc>`** to close it.

`:MermaidHover` does the same thing as a command.

## Configuration

Defaults:

```lua
require("mermaid-hover").setup({
  cmd = "mermaid-ascii", -- rendering binary (must be on PATH)
  args = {},             -- extra flags, e.g. { "--ascii" } for plain ASCII, { "-x", "8" }
  keymap = "K",          -- buffer-local trigger; "" to disable
  filetypes = { "markdown" },
  border = "rounded",
  winblend = 0,          -- float transparency; 0 = opaque (diagrams need a solid backdrop)
  max_width = 120,
  max_height = 40,
  lsp_fallback = true,   -- outside a mermaid block, K falls through to vim.lsp.buf.hover
})
```

> If your config sets a global `vim.opt.winblend`, the float would otherwise
> inherit it and the buffer text would bleed through the diagram. This plugin
> forces `winblend = 0` by default for that reason.

### Tightening large diagrams

`mermaid-ascii` spaces nodes generously (`paddingX`/`paddingY` default to 5),
so big `flowchart TD` graphs render tall and sparse. Pass tighter spacing via
`args`:

```lua
require("mermaid-hover").setup({ args = { "-x", "3", "-y", "2" } })
```

### Coexisting with an LSP `K` mapping

Many configs map `K` to `vim.lsp.buf.hover` on `LspAttach`. Because that mapping is
applied *after* `FileType`, it would otherwise clobber this plugin's `K`. The plugin
re-asserts its keymap on `LspAttach` (deferred so it wins), and `hover()` falls back to
LSP hover when the cursor isn't in a ```` ```mermaid ```` block — so `K` does the right
thing in both places. Set `lsp_fallback = false` to get a notification instead of LSP
hover outside mermaid blocks.

## Development

```sh
make test   # runs the plenary busted suite headless
```

Modules (all independently testable):

| Module                 | Responsibility                                            |
| ---------------------- | --------------------------------------------------------- |
| `mermaid-hover.detect` | pure: find the ```mermaid block containing a cursor row   |
| `mermaid-hover.render` | wrap `vim.system` to pipe source through `mermaid-ascii`  |
| `mermaid-hover.window` | open the non-focusable scratch float                      |
| `mermaid-hover.config` | default options                                           |
| `mermaid-hover.init`   | `setup()` / `hover()` orchestration, keymap, user command |
