# Your first screen

Describe a bakery’s orders, then open the page in a browser.

<img src="/images/orders-dark.avif" width="1180" height="640" alt="The finished page. It has a menu on the left, two figures, and a table with three orders." />

## Describe it

Put this in `src/main.ferro`:

```ferro
namespace app;

pub fn orders(theme_id: str) -> AppShellTemplate {
    let app: AppShellBuilder = AppShellBuilder.new("Morning orders")
    app.with_theme(theme_id)

    let nav: Vec<SidebarNavItem> = Vec.new()
    nav.push(SidebarNavItem { id: "today", label: "Today", active: true })
    nav.push(SidebarNavItem { id: "week", label: "This week", active: false })
    nav.push(SidebarNavItem { id: "recipes", label: "Recipes", active: false })
    app.add_sidebar_node(UiNode.SidebarNav(SidebarNav { title: "Bakery", items: nav, footer: Vec.new() }))

    let bar: Vec<UiNode> = Vec.new()
    let add: UiButton = UiButton.primary("add", "Add order", "add_order")
    ui_push_button(mut bar, mut add)
    app.add_toolbar(Toolbar { id: "bar", items: bar })

    app.add_center_node(UiNode.MetricCard(MetricCard.new("Loaves", "48", "12 are in the oven")))
    app.add_center_node(UiNode.MetricCard(MetricCard.new("Next pickup", "07:30", "Order 3, two rye")))

    let rows: Vec<ListRow> = Vec.new()
    let r1: ListRow = ListRow.new("o1", "Corner cafe", "20 rolls, 6 baguettes")
    r1.badges.push(UiBadge.new("Ready", BadgeKind.Status))
    rows.push(r1)
    let r2: ListRow = ListRow.new("o2", "School kitchen", "18 wholemeal loaves")
    r2.badges.push(UiBadge.new("Baking", BadgeKind.Status))
    rows.push(r2)
    let r3: ListRow = ListRow.new("o3", "Market stall", "2 rye, 2 seeded")
    r3.badges.push(UiBadge.new("Waiting", BadgeKind.Status))
    rows.push(r3)
    let cols: Vec<str> = Vec.new()
    cols.push("Customer")
    cols.push("Status")
    app.add_center_node(UiNode.DataTable(DataTable.new("orders", cols, rows)))
    app.build()
}
```

`AppShellBuilder` holds the screen. You add parts to its toolbar, sidebar and centre, and `build` returns the finished description.

## Draw it

Add this below:

```ferro
pub fn main() -> u8 {
    let t: ThemeTokens = resolve_theme_by_id("ferro")
    std.sys.Stdio.write_out(HtmlCssRenderer.new().render_shell(orders("ferro"), t))
    0u8
}
```

## Open it

```sh
ferro run . > orders.html && open orders.html
```

On Linux, use `xdg-open` in place of `open`.

The menu in the corner changes the theme. The button does nothing yet: see [clicks](clicks).
