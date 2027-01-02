# Check a screen

`audit_document` reads the description of a screen and lists what breaks the rules.

```ferro
pub fn check(shell: AppShellTemplate) -> UiAuditReport {
    audit_document(create_document_with_factory(MacOsSystemControlFactory.new(), "main", "Orders", shell))
}
```

Use it in a test:

```ferro
test "two main buttons fail" {
    let app: AppShellBuilder = AppShellBuilder.new("New order")
    app.add_center_node(UiNode.Button(UiButton.primary("save", "Save order", "save_order")))
    app.add_center_node(UiNode.Button(UiButton.primary("send", "Send order", "send_order")))
    let rep: UiAuditReport = check(app.build())
    assert !rep.ok
    assert rep.violations[0u64].rule == "A002"
}
```

## The rules

| Rule | It fails when |
|---|---|
| `A001` | A row has more than two badges |
| `A002` | A screen has more than one main button |
| `A003` | A field has no label. In some controls, when a placeholder is too long |
| `A004` | There are more than two toolbars. In some controls, when a placeholder is over 40 characters |
| `A005` | The centre can get narrower than 480 pixels |
| `A006` | A table with one page shows page buttons |
| `A007` | The window’s own buttons can cover the sidebar |
| `A008` | The sidebar and centre are too wide for a small window |
| `A009` | A control that needs a name has none |
| `A010` | A control with its own colours has contrast below 4.5:1 |
| `A011` | A smallest size is larger than the largest size |

## What it doesn’t check

It reads the description, and not the finished page. It can’t see text that is cut off, the size of a button, or whether a keyboard reaches everything. Check those in a browser.

Rules inside a larger control run when you call its `audit_control`.
