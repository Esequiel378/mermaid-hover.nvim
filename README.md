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
  max_width = 120,
  max_height = 40,
})
```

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
