# Use a control

Turn a control into a node, add it to the screen, and include its styles.

## Add it

```ferro
pub fn with_calendar(theme_id: str) -> AppShellTemplate {
    let t: ThemeTokens = resolve_theme_by_id(theme_id)
    let app: AppShellBuilder = AppShellBuilder.new("Pickup dates")
    app.with_theme(theme_id)
    let dates: DateRangePicker = DateRangePicker.new("dates", "Pickup dates", "2026-12-31", "2027-01-06", "This week")
    app.add_center_node(dates.to_custom_node(t))
    app.build()
}
```

`to_custom_node` is on every control in the [list](catalogue).

## Include its styles

A page from `render_shell` has styles for the basic parts only. Without the rest, a calendar comes out as plain text. Add the style functions that the control needs:

```ferro
pub fn styled(html: str) -> str {
    let css: str = ""
    css.push(emit_deterministic_atom_css())
    css.push(emit_enterprise_inputs_pro_css())
    inject_style_before_head_close(html, css)
}
```

Then pass the finished page through it:

```ferro
let html: str = HtmlCssRenderer.new().render_shell(with_calendar("ferro"), resolve_theme_by_id("ferro"))
std.sys.Stdio.write_out(styled(html))
```

The [list of controls](catalogue) names the style functions for each one. Always include `emit_deterministic_atom_css`, which has the shared parts.

## See one first

The [catalogue on the home page](/#controls) shows each control with its code.
