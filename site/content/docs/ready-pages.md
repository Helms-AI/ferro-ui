# Start from a ready page

Nine page types come filled with sample content, so you can see a whole screen at once.

| Page | Make it with |
|---|---|
| Dashboard | `DashboardPage.new(title)` |
| List and detail | `MasterDetailPage.new(title)` |
| Settings | `SettingsPage.new(title)` |
| Steps | `WizardPage.new(title, step, total_steps)` |
| Workbench | `WorkbenchPage.new(title, project_name)` |
| Assistant | `AssistantPage.new(title, protocol)` |
| Theme workbench | `ThemeWorkbenchPage.new(title)` |
| Design specimen | `DesignSpecimenPage.new(title)` |
| Controls gallery | `ControlsGalleryPage.new(title)` |

```ferro
let t: ThemeTokens = resolve_theme_by_id("paper")
match SettingsPage.new("Bakery settings").build_page_shell(t) {
    .Ok(shell) => std.sys.Stdio.write_out(HtmlCssRenderer.new().render_shell(shell, t)),
    .Err(problem) => std.sys.Stdio.write_out(problem),
}
```

The sample figures are made up. Replace them before anyone relies on the page.
