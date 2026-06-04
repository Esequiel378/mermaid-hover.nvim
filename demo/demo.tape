# Record with: vhs demo/demo.tape   (run from the project root)
Output demo/mermaid-hover.gif

Require nvim

Set Shell "bash"
Set FontSize 16
Set Width 1100
Set Height 720
Set Padding 24
Set Theme "Catppuccin Mocha"
Set TypingSpeed 70ms

Hide
Type "nvim -u demo/init.lua demo/demo.md"
Enter
Sleep 2s
Show
Sleep 800ms

# --- Flowchart: peek render ---
Type ":10"
Enter
Sleep 600ms
Type "K"
Sleep 2200ms

# enter the float, then close it
Type "K"
Sleep 1400ms
Type "q"
Sleep 900ms

# --- Sequence diagram: peek render ---
Type ":18"
Enter
Sleep 600ms
Type "K"
Sleep 2600ms

# close everything
Escape
Type ":q!"
Enter
Sleep 600ms
