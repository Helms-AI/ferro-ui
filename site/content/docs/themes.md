# Choose a theme

Pass a theme’s name, and the whole screen follows.

<img src="/images/orders-light.avif" width="1180" height="640" alt="The same order page in the Paper theme: white panels, dark text and a blue button." />

| Theme | Name in code |
|---|---|
| Ferro | `ferro` |
| Ferro Light | `ferro-light` |
| Obsidian | `obsidian` |
| Paper | `paper` |
| Cobalt | `cobalt` |
| Cobalt Light | `cobalt-light` |
| High Contrast | `high-contrast` |

```ferro
let t: ThemeTokens = resolve_theme_by_id("paper")
```

A name that it doesn’t know gives you `ferro`, without an error.

To make your own theme, use [Ferro Theme](https://github.com/Helms-AI/ferro-theme), which Ferro UI takes its colours from.
