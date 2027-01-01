# Choose an output

Three renderers take the same screen and the same theme.

| Output | Renderer | What you get |
|---|---|---|
| Web page | `HtmlCssRenderer` | One HTML file, with its styles and a small script inside |
| Terminal | `TuiAnsiRenderer` | Lines of text with 24-bit colour codes |
| SwiftUI | `SwiftUiIrRenderer` | JSON that describes the screen and its colours |

Each one has `new()` and `render_shell(shell, tokens)`:

```ferro
let t: ThemeTokens = resolve_theme_by_id("ferro")
std.sys.Stdio.write_out(TuiAnsiRenderer.new().render_shell(orders("ferro"), t))
```

## Web page

The page needs no framework. Its script tries to open a live connection at `/api/realtime/sse`. If your server doesn’t have that address, the page still works, and the browser’s console shows a failed request.

## Terminal

The screen comes out as a list, from top to bottom. It doesn’t put the sidebar beside the content, and it doesn’t react to keys. For a terminal app that people can use, look at [Ferro TUI](https://github.com/Helms-AI/ferro-tui).

## SwiftUI

The output is JSON, and nothing in the package draws it. Your app has to decode it and choose a view for each `kind`. The [Swift package](swift) is a separate thing.
