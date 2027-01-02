# Lay out a screen

A screen has a toolbar, a sidebar, a centre, an inspector, a dialog and a status bar. Use the parts that you need.

| Part | Add to it with |
|---|---|
| Toolbar | `add_toolbar(toolbar)` |
| Sidebar, on the left | `add_sidebar_node(node)` |
| Centre | `add_center_node(node)` |
| Inspector, on the right | `with_inspector_visible(title, true)`, then `add_inspector_node(node)` |
| Dialog | `with_modal(dialog)` |
| Status bar | `add_status_node(node)` |

## Widths

The sidebar is 248 pixels wide and the centre is at least 520. Change them with `with_sidebar_width` and `with_min_center_width`.

The [checks](checks) ask for a centre of 480 pixels or more, a sidebar of 420 or less, and a total of 1,280 or less.

## Parts that go in

A node is one of the `UiNode` choices: `Text`, `Button`, `Badge`, `Input`, `Toggle`, `Divider`, `Picker`, `Progress`, `FormField`, `MetricCard`, `ListRow`, `Toolbar`, `StatusBanner`, `SidebarNav`, `SplitPane`, `DataTable`, `InspectorPanel` or `ModalDialog`.

Everything else in the [list of controls](catalogue) goes in as a `Custom` node: see [use a control](controls).
