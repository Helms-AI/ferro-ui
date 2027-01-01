# Write from right to left

Use `with_dir` for languages such as Arabic and Hebrew.

```ferro
let page: HtmlCssRenderer = HtmlCssRenderer.with_dir(TextDir.Rtl)
std.sys.Stdio.write_out(page.render_shell(orders("paper"), resolve_theme_by_id("paper")))
```

The page gets `dir="rtl"`. Ferro UI doesn’t translate your text, and some labels inside the controls are in English and can’t be changed.
