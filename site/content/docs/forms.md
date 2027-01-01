# Build a form

Give every field a label that stays on the screen.

```ferro
pub fn form_screen() -> AppShellTemplate {
    let app: AppShellBuilder = AppShellBuilder.new("New order")
    let who: UiInput = UiInput.new("customer", "Customer", "Corner cafe", "", "set_customer")
    app.add_center_node(UiNode.FormField(FormField { input: who, help_text: "As it is on the invoice" }))
    app.add_center_node(UiNode.Toggle(UiToggle.new("early", "Collect before 7", false, "set_early")))
    app.add_center_node(UiNode.Button(UiButton.primary("save", "Save order", "save_order")))
    app.build()
}
```

- `UiInput.new` takes the id, label, placeholder, value and action.
- `UiToggle.new` takes the id, label, whether it is on, and the action.
- `FormField` adds a line of help below the input.

A field without a label fails the [checks](checks), and so does a placeholder of more than 40 characters.
