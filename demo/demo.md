# mermaid-hover.nvim

Hover a mermaid block and render it as ASCII — just press K.

## Flowchart

```mermaid
flowchart LR
  Edit --> Hover
  Hover --> Render
  Render --> Float
```

## Sequence

```mermaid
sequenceDiagram
  Editor->>Renderer: source
  Renderer-->>Editor: ascii
  Editor->>Float: show
```
