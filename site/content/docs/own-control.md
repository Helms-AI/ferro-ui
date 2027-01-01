# Write your own control

Implement `CustomControl` and your control works in all three outputs.

```ferro
pub struct OvenTimer {
    pub id: str,
    pub label: str,
    pub minutes: u32,
}

impl CustomControl for OvenTimer {
    fn control_kind(self) -> str { "oven_timer" }
    fn slot_name(self) -> str { "center" }
    fn audit_control(self) -> Vec<UiAuditViolation> {
        let out: Vec<UiAuditViolation> = Vec.new()
        if self.label == "" {
            out.push(UiAuditViolation { rule: "A003", node_id: self.id, message: "OvenTimer needs a label" })
        }
        out
    }
    fn to_custom_node(self, tokens: ThemeTokens) -> UiNode {
        let html: str = "<p class=\"oven\"><strong>"
        push_html_esc(mut html, self.label)
        html.push("</strong> ")
        html.push_u64(self.minutes.to_u64())
        html.push(" minutes</p>")
        let text: str = self.label
        text.push(": ")
        text.push_u64(self.minutes.to_u64())
        text.push(" minutes")
        UiNode.Custom { kind: "oven_timer", id: self.id, slot: "center", props_json: "{}", fallback_html: html, fallback_text: text }
    }
}
```

- `fallback_html` is what the web page shows, and `fallback_text` is what the terminal shows.
- Pass text from people through `push_html_esc`. Ferro UI puts your `fallback_html` in the page as it is.
- `audit_control` returns the problems that you find in your own control.

## Use it

```ferro
test "my own control" {
    let t: ThemeTokens = resolve_theme_by_id("ferro")
    let app: AppShellBuilder = AppShellBuilder.new("Ovens")
    let timer: OvenTimer = OvenTimer { id: "rye", label: "Rye", minutes: 12u32 }
    app.add_center_node(timer.to_custom_node(t))
    let shell: AppShellTemplate = app.build()
    assert HtmlCssRenderer.new().render_shell(shell, t).contains("<strong>Rye</strong> 12 minutes")
    assert TuiAnsiRenderer.new().render_shell(shell, t).contains("Rye: 12 minutes")
}
```
