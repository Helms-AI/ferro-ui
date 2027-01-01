# Respond to clicks

Tell a button to send its click, then answer it on your server.

## Send the click

An action name on its own isn’t enough in version 0.7.2. Add `with_on_click`:

```ferro
let add: UiButton = UiButton.primary("add", "Add order", "add_order")
add.base.with_on_click("add_order")
```

Without the second line, the button looks right and sends nothing.

Every control with a `base` has the same function, and also `with_on_input`, `with_on_change` and `with_on_submit`. The script in the page sends clicks, input and changes. It doesn’t send the others.

## What your server gets

The page sends a `POST` to `/api/events`:

```json
{
  "schema_version": 1,
  "corr_id": "ui-1767250800000",
  "kind": "action",
  "target_id": "add",
  "value": ""
}
```

`target_id` is the control’s id, and not the action’s name. Use ids that tell your server what to do.

For input and changes, `kind` is `input` or `change`, and `value` holds the new value.

## Keep it safe

The page doesn’t prove who sent the event, so check that on your server.

If the request fails, the page doesn’t tell the person. Show the result yourself.
