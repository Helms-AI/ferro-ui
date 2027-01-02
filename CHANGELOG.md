# Changelog

All notable changes to **Ferro UI** (`Helms-AI/ferro-ui`) are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.11.0] - 2027-01-02

### Added
- **Version label (Mac):** `FerroVersionLabel(BuildIdentity.version)` in `FerroUIWindow` shows the app's version as quiet text, such as `0.5.0` or `0.6.0 Preview`. A click copies the full version for a bug report.

## [0.10.1] - 2027-01-02

### Fixed
- **Switch knobs are easy to see (web):** the knob stays white, unless white falls below 3:1 contrast on the switch and the theme's own color does not. Then it uses the theme's color. This changes switches that are on in Obsidian, Cobalt, High Contrast and themes with a light accent, and switches that are off in High Contrast, where the knob was invisible. The Mac components have no switch of their own.

## [0.10.0] - 2027-01-02

### Added
- **Optional theme style file:** web and Swift components follow `<author>.<id>.ferro-style.json` when it is installed beside a theme. It can set overlay, link, hover and selected colors, corners, line widths, text sizes and weights, icon weight, code and diff colors, and the rest of the terminal colors. Without one, themes look as they did, apart from the fixes below.
- **Style files in Swift:** `FerroThemeReader` reads and watches the style file. `FerroThemeSnapshot.style` gives typed values, a status and a reason. `FerroThemeResolver.resolve(preferences:source:style:system:contentRevision:)` previews one. Existing initializers, calls and saved JSON still work.
- **Style files on the web:** `UiThemeSelection.for_styled_package` loads a theme with its style, and `render_styled` draws it in the HTML and SwiftUI interface renderers.
- **Code colors:** code blocks mark keywords, text, comments, types, functions and numbers, so a style can color them. Without a style they keep one color.
- **`LiveScene` (`molecules/display`):** a sized place for a scene that the app's own script draws. It shows a still picture until the script sets `data-scene-state="ready"`, and keeps the picture if the script fails. It needs an id, a label, a module script, a still picture and a height (`Fixed` or `Fill`). It refuses scripts from other hosts. The terminal and SwiftUI outputs show the label. Include `emit_media_overlays_utilities_css`.
- **Audit rule `A012`:** a live scene has no usable still picture, script address, id or height.
- **`ui.genui_protocol` (new package, no host permissions):** the generative UI contract, the A2UI and OpenUI protocols, their test kit, the `LlmTransport` contract and the offline `ReplayLlmTransport`. They moved here from `ui.genui`, which depends on it, so a project that uses `ui.genui` needs no change.

### Changed
- **Theme engine:** both UI packages and the bundled `theme.wasm` use ferro-theme `v0.7.1`. Built-in themes keep their colors.
- **Web pages connect only when you ask (may need a change):** `HtmlCssRenderer` and `BrowserDomJsRuntime` no longer open a connection to `/api/realtime/sse` by themselves. An app that relied on it gives the address: `HtmlCssRenderer.new().with_realtime("/api/realtime/sse", "sse")`. `render_shell_with_runtime` with an address works as before. Without an address, a page still sends actions and switches themes, and `FerroUI.rtState.state` is `disconnected`.

### Fixed
- **Heading font (web):** a theme that chooses its own heading font, such as Georgia or Menlo, now shows it in page, section, card, dialog and Markdown headings. Before, only Swift did. Themes that keep the default heading font look the same.
- **Badges in toolbars and stacks (web):** a badge keeps its own height instead of stretching to the height of the row.
- **Message actions in a narrow dock (Swift):** "Not helpful" stays on one line at the widest spacing. The token count moves to the next line.
- **Each package works on its own:** a project that depends on one package, such as `ui.renderers`, now type-checks. Before, it failed with hundreds of errors until the project listed almost every package. Every package declares what it uses, without cycles, and a test checks each one alone.
  - `UiNode`, the components it holds and the code that draws them moved into `ui.core`. Component files are in `src/ui/core/nodes/<tier>/`. Names and behavior are the same.
  - Run `ferro pkg lock` after you update. A project that loads the packages by local path must add `ui.genui_protocol` to its list.

## [0.9.0] - 2027-01-02

### Added
- **Swift controls follow the whole theme:** `FerroThemeTokens.details` carries a theme's corners, spacing, motion, fonts, soft status fills, focus ring, rail and row colors, and terminal colors. Existing initializers and saved JSON still work.
- **Styles for controls that had none (web):** edge tabs, the ruler, review cells, the reserve meter and `Surface`.
- **Accent text color (Swift):** `FerroThemeTokens.accentText`, its SwiftUI color `accentTextColor` and `FerroThemeSnapshot.accentText` give the color for words and links in the accent color. Existing initializers, saved JSON and snapshots without the value still work and get a readable color.

### Changed
- This library is checked, tested and released with `ferro-kit` and the shared pipeline, like every other Ferro repository.
- **Theme engine:** both UI packages and the bundled `theme.wasm` use ferro-theme `v0.6.1`.
- **Web controls follow the whole theme:** buttons, inputs, badges, toggles, cards, rows, sidebars, terminals, logs and code blocks read the values the theme engine already sends. A theme with square corners is now square everywhere except meters, scroll thumbs, dots and toggles.
- **Spacing has a limit:** a theme's spacing steps stop at twice their default, so a wide theme cannot push controls off screen.
- **No motion means no motion:** when a theme's durations are zero, transitions and looping indicators stop.
- **Default web look:** button text is semibold, focus rings are 2px, disabled controls share one opacity, terminal prompts are green, the splitter is a 1px line with the same 8px drag area, and the current review cell uses the reasoning color.
- **Default Swift look:** status fills, the collapsed rail and table row lines use the theme's own colors, the reasoning icon uses the reasoning color, and the prompt and search boxes show a thin gray outline while the person types in them (`FerroThemeTokens.fieldFocus`).

### Fixed
- **Red words in the dark Ferro theme are readable:** links, slash commands, citation numbers, active labels and other words in the accent color use the theme's accent text color, on the web and in Swift. In dark Ferro that is coral `#ff978b`. The other built-in themes look the same. Icons, fills, borders and focus rings keep the accent, and so does a control with its own accent.

## [0.8.1] - 2027-01-01

### Added

- **Website (`site/`):** The source of a website and documentation for Ferro UI. No package or library depends on it.

### Fixed

- **`FerroUIWindow` by Git URL (`Package.swift`):** An app that loads Ferro UI by Git URL can now use `FerroUIWindow`. In 0.8.0 only the package in `hosts/swift-ferro-ui` offered it, and SwiftPM reads the package at the repository root.

## [0.8.0] - 2027-01-01

### Changed

- Both UI packages that depend on `@ferro/theme@2` now use the released `v0.4.0` engine.
- Shells and Showcase render the full token set for every selectable theme. Returning to a patched or custom theme restores the supplied snapshot. Density and safe-area styles no longer reapply the initial palette.
- SwiftUI IR includes the rail, row border, reasoning colors, chart palette, terminal colors and atom radii from the supplied snapshot.
- **`ui.host_adapters` (`src/ui/host_adapters/`, new package, `caps: [.Fs, .Process]`):** The two providers that need file or process access moved here from `ui.core`: `JsonlFileStateStore` (`jsonl_file_state_store.ferro`) and `FerroJsExternalAdapter` (`js_external_adapter.ferro`). A project that uses either one adds a dependency on `ui.host_adapters`. `ui.core` now declares `caps: []`.
  - The rest of `@ferro/state-store@1` and `@ferro/js-bridge@1` stays in `ui.core`: the `StateStore` and `UiJsRuntime` traits, `MemoryStateStore`, `EdgeKvStateStore`, `InlineExprJsRuntime`, `BrowserDomJsRuntime`, the policy check and both TCKs. A project that uses only these needs no change.
  - `JsonlFileStateStore` keeps its entries in a `MemoryStateStore` (field `table`) instead of its own `keys` and `values`. Read entries with `get_state` and `list_keys`.

### Added

- `UiThemeSelection` handles explicit theme choices and optional system light and dark variants. Settings and the browser bridge use the same `switch_theme` action.
- `render_snapshot` accepts resolved appearances in HTML, ANSI and SwiftUI IR. FerroUIKit controls accept tokens converted from the shared `FerroUIThemeKit` snapshot with `try FerroThemeTokens(snapshot: snapshot)`.
- **`FerroUIWindow` (`hosts/swift-ferro-ui/Sources/FerroUIWindow/`, new Swift library):** `FerroTitlebarChrome` centers the window's close, minimize and zoom buttons in a top bar that the app draws itself. `FerroTitlebarMetrics` holds the bar's height (50 points) and the inset that clears the buttons (80 points). It is meant to replace the `TitlebarChromeConfigurator` copies in FerroCapture, FerroMemories and Ferro Designer. It depends on no other target, so an app can use it without the assistant.
- **`examples/pure_consumer`:** A consumer that loads every package except `ui.host_adapters`, as a project that uses Ferro UI by Git path does. The test `host_adapters_02_consumer_without_host_adapters_builds_and_runs` (`tests/events_and_js_bridge_tests.ferro`) builds and runs it, so a name that the pure packages use cannot move out of their reach unnoticed.

## [0.7.3] - 2027-01-01

### Fixed

- **`FerroPromptComposer` prompt box height (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Molecules/FerroPromptComposer.swift`):** The prompt box took all the height it was offered, up to 140 points, even when it was empty. In a short dock that pushed the model menu and `Send` below the dock's edge. The box is now as tall as its text: one line when empty, a line more for each line typed, and at most 140 points, after which the text scrolls inside it.
  - The placeholder sits where typed text appears. It was 6 points lower.
- **List of slash commands:** The list opened on top of the prompt box and hid what the person typed. It now opens above the composer. It shows at most six commands and ends after a whole row.
- **`FerroChatThread` without messages (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Organisms/FerroChatThread.swift`):** The title, the starter prompts and the trailing feed did not scroll. When they were taller than the dock they pushed the composer out of it. They now scroll.
- **Tables in `FerroMarkdownView`:** A table was as wide as its text and ran off the side of the panel, with no sign that it scrolled. A table now fits the panel: narrow columns keep their width, wide columns share the rest and wrap their text. Only a table with more columns than the panel has room for scrolls sideways, at a column width of at least 88 points, and shows a scroll bar.
- **Model menu in `FerroPromptComposer`:** The menu ignored an option's `group`. Options of more than one group are now listed under a heading for each group, in the order the groups first appear.

## [0.7.2] - 2026-12-31

### Fixed

- **`FerroChatThread` transcript scrolling (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Organisms/FerroChatThread.swift`):** The transcript now follows its latest message only while the end is in view.
  - It opens at the latest message, without a scroll into place: on first appearance, for the first messages of an empty transcript and when the conversation changes.
  - While the end is in view, new messages, streamed text, thinking text, tool rows, the trailing feed and a shorter viewport keep it in view. The view moves at once, without animation.
  - After the person scrolls up, nothing moves the view. A wheel, trackpad or scroller move is told apart from content that grew and from a scroll the view made itself, so a move made while a reply streams is not undone.
  - Scrolling back to the end, pressing `Latest` or sending a prompt follows again.
  - A reasoning trace, tool call or host disclosure the person opens stays where it is instead of being pushed out of view.
  - A transcript a host keeps alive behind another tab keeps its place.
- **Blank transcript at the end of a conversation:** The transcript loaded its rows as they scrolled into view, so it only guessed how long the conversation was. With messages of very different lengths the guess could be far too long, and the end of the transcript then showed no message. It now lays out every row of what it shows, so the length is measured.
  - A long conversation shows its latest page of messages, about six screens of a side dock. Sending a prompt and opening another conversation or search start over at the latest page.
  - Search and `Export .md` still cover every message.
- **The message being read keeps its place:** While the person is scrolled up, the message at the top of the view stays where it is when earlier messages are shown, when messages above it change height and when the dock gets another width. It is put back in the layout pass, so no frame shows it somewhere else.
- **Transcript search:** While a query is set the transcript lists matching messages only, without the trailing feed. Changing the query shows the latest match, clearing it shows the latest message, and a query with no match says so.
- **`FerroToolCallCard`:** Opening and closing the payload is not animated under Reduce Motion.

### Added

- **`Latest` bar in `FerroChatThread` (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Molecules/FerroTranscriptLatestBar.swift`, internal):** A bar docked under the transcript, shown only while its end is out of view. Its `Latest` button returns to the end. It says when new content arrived below. It takes its own layout space and fits a 280 pt dock.
- **`Show earlier` row in `FerroChatThread` (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Molecules/FerroTranscriptEarlierBar.swift`, internal):** The first row of a transcript that has earlier messages it does not show. It says how many there are, and its button shows the page before. It fits a 280 pt dock.
- **`FerroTranscriptWindow` (`hosts/swift-ferro-ui/Sources/FerroUIKit/FerroTranscriptWindow.swift`, `package` access):** Decides which messages a transcript lays out: pages of about 120 lines of text, counted from the latest message.
- **`FerroTranscriptDisclosure` and `EnvironmentValues.ferroTranscriptDisclosure` (public):** A view a host puts inside `FerroChatThread` calls `personOpened(settlingAfter:)` just before a disclosure opens, so the transcript keeps it in place.
- **`FerroTranscriptFollow`, `FerroTranscriptTail` (`hosts/swift-ferro-ui/Sources/FerroUIKit/FerroTranscriptFollow.swift`):** The follow rules as a pure state type with named events and one scroll command. They have `package` access and are used by `FerroChatThread`.
- Added Swift Testing coverage: the follow rules and the message-list comparison (`FerroUIKitTests/FerroTranscriptFollowTests.swift`), the pages (`FerroUIKitTests/FerroTranscriptWindowTests.swift`), the scroll view measurement and the row that keeps its place (`FerroUIAssistantTests/FerroScrollViewportReaderTests.swift`) and the transcript in a window driven by wheel events and clicks (`FerroUIAssistantTests/FerroChatThreadScrollTests.swift`).

### Changed

- Bumped SemVer lockstep (`VERSION`, `src/ui/core/version.ferro`, `README.md`, `CHANGELOG.md`, and all 11 `package.ferro` manifests) to `0.7.2`.

## [0.7.1] - 2026-12-31

### Added

- **`FerroThinkingIndicator` (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Organisms/FerroChatThread.swift`):** Reusable animated 3-dot pulsing indicator with staggered opacity/scale animation respecting `@Environment(\.accessibilityReduceMotion)` and live status labels (`"Thinking…"`, `"Working…"`, `"Streaming…"`).
- **Streaming cursor bar (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Atoms/FerroMarkdownView.swift`):** Subtle pulsing accent cursor bar (`tokens.accentColor`, honoring `accessibilityReduceMotion`) appended to the end of the final visible block while `streaming == true`.
- Added Swift Testing coverage in `hosts/swift-ferro-ui/Tests/FerroUIAssistantTests/FerroUIAssistantTests.swift` for `FerroThinkingIndicator` across themes and `FerroStreamState` variants, streaming/thinking `FerroChatThread` messages, `FerroMarkdownView(streaming: true)` across all block variants, and `FerroPromptComposer` slash-popover layout invariance.

### Changed

- **`FerroChatThread` auto-scroll & reasoning disclosure:** Wrapped the transcript `ScrollView` in `ScrollViewReader` with bottom anchor `"ferro-chat-bottom-anchor"` to smoothly scroll on new messages or streaming updates (`bodyMarkdown`, `thinkingMarkdown`, `toolCalls`, `streamState`), replaced the static header dot and `"Working…"` text with `FerroThinkingIndicator`, and updated `reasoningDisclosure` to auto-open while `streamState == .thinking` and smoothly collapse on transition out unless explicitly opened by the user.
- **`FerroPromptComposer` wide editor density:** Tightened `editorMinHeight` in wide non-compact mode (`!isCompact`) to `34` (instead of `64`/`36`) to maximize transcript height in Bottom docks.
- Bumped SemVer lockstep (`VERSION`, `src/ui/core/version.ferro`, `README.md`, `CHANGELOG.md`, and all 11 `package.ferro` manifests) to `0.7.1`.

### Fixed

- **Bottom-dock slash popover layout (`hosts/swift-ferro-ui/Sources/FerroUIAssistant/Molecules/FerroPromptComposer.swift`):** Anchored `slashSuggestions` as a scrollable floating overlay above the composer bounds (`.overlay(alignment: .topLeading)` + `.alignmentGuide(.top)` + `.zIndex(20)`, capped at `160pt` height) so typing `/` in a `260pt` Bottom dock never pushes the model/effort/mode/Send bar off-screen.

## [0.7.0] - 2026-12-31

### Added

- **macOS 14+ SwiftPM Host Package (`hosts/swift-ferro-ui`, package identity `swift-ferro-ui`):**
  - **`FerroUIKit`** (pure Swift, zero SwiftUI/AppKit imports): `FerroRgb`, `FerroThemeTokens`, `FerroDockEdge`, `FerroExecutionAccessLevel`, `FerroConversationScopeKind`, `FerroChatRole`, `FerroStreamState`, `FerroMessageFeedback`, `FerroToolStatus`, `FerroChatToolTrace`, `FerroToolApprovalArg`, `FerroToolApprovalItem`, `FerroCitationItem`, `FerroChatArtifactCard`, `FerroChatMessage`, `FerroComposerOption`, `FerroSlashCommand`, `FerroSplitterMath`, `FerroAssistantStreamEventKind` + `FerroAssistantStreamEvent` (all 11 `@ferro/assistant-stream@1` event kinds with Codable wire parity), `FerroChatThreadReducer` (`apply`, `filterMessages`, `exportMarkdown`), and streaming-safe `FerroMarkdownParser`.
  - **`FerroUIAssistant`** (macOS 14+ SwiftUI controls driven 100% by `FerroThemeTokens`): Atoms (`FerroSplitter`, `FerroEdgeTabHandle`, `FerroExecutionAccessBadge`, `FerroActionMenu`, `FerroMarkdownView`), Molecules (`FerroConversationScopeBar`, `FerroToolCallCard`, `FerroToolApprovalCard`, `FerroCitationInspector`, `FerroPromptComposer`), and Organisms (`FerroChatThread`, `FerroAssistantDock`).
  - Added Swift Testing suites in `hosts/swift-ferro-ui/Tests/FerroUIKitTests/` and `hosts/swift-ferro-ui/Tests/FerroUIAssistantTests/` and wired `smoke-cmd: "swift test --package-path hosts/swift-ferro-ui"` in `.github/workflows/ferro.yml`.

### Changed

- Bumped SemVer lockstep (`VERSION`, `src/ui/core/version.ferro`, `README.md`, `CHANGELOG.md`, and all 11 `package.ferro` manifests) to `0.7.0`.

## [0.6.2] - 2026-12-31

### Changed

- **Canonical `ferro pkg` workspace resolution (`Helms-AI/ferro@v0.4.2`):** Removed the temporary `../ferro-theme/src/theme` entry from `workspace.ferro`, updated `src/ui/core/package.ferro` to use `Dep { name: "theme", source: .Git { url: "github:Helms-AI/ferro-theme", tag: "v0.3.1" } }`, and committed root `package.lock` generated and verified with `ferro pkg lock` and `ferro pkg fetch --frozen`.
- **CI workflow upgrade:** Updated `.github/workflows/ferro.yml` to `Helms-AI/ferro-workflows@v1.3.1` (`workflows-ref: v1.3.1`, `ferro-version: "0.4.2"`), retaining `deps: "Helms-AI/ferro-theme@v0.3.1"` temporarily for `examples/*/plugger.lock` on clean CI runners.
- Bumped SemVer lockstep (`VERSION`, `src/ui/core/version.ferro`, `README.md`, `CHANGELOG.md`, and all 11 `package.ferro` manifests) to `0.6.2`.

## [0.6.1] - 2026-12-31

### Added

- **Canonical `package.ferro` manifests for all 11 monorepo members** (`ui.core`, `ui.atoms`, `ui.molecules`, `ui.organisms`, `ui.templates`, `ui.pages`, `ui.sys_controls`, `ui.genui`, `ui.renderers`, `ui.real_time`, `ui.docs`): minimal `caps` (`[.Fs, .Process]` on `ui.core`/`ui.docs`, `[.Env, .Fs, .Process]` on `ui.genui`, `[]` on all others), omitted `src` (`parse_package_manifest` forbids `src: "."`), sibling `deps`, and `ui.core` wired to `github:Helms-AI/ferro-theme@v0.3.1`.
- Migrated `workspace.ferro` to canonical `Workspace { members: [...] }` syntax (`../ferro-theme/src/theme` temporarily retained for `ferro v0.3.0` CI until `Helms-AI/ferro` releases `v0.4.0`).
- **Single-instance PID reload in UI Studio:** Added `--pid-file <path>` (default `/tmp/ferro_genui_studio.pid`) to `examples/studio/main.ferro` so `studio serve` stops any previous verified Studio instance before binding, writes its own PID after bind succeeds, and logs `pid=<N>`, covered by `genui_studio_05_single_instance_pid_reload` in `tests/genui_studio_tests.ferro`.

### Changed

- **Example lockfiles & UI Studio stylesheets:** Updated `examples/studio/plugger.lock`, `examples/showcase/plugger.lock`, and `examples/workbench/plugger.lock` to register all 359 atomic components across all 4 targets, wired `emit_forms_overlays_nav_css()`, `emit_selection_data_nav_css()`, `emit_authoring_scheduling_ai_css()`, and `emit_media_overlays_utilities_css()` into `examples/studio/main.ferro`, and added corresponding smoke assertions to `tests/genui_studio_tests.ferro`.

### Fixed

- Excluded `package.ferro` and `workspace.ferro` from `dx_walk_tier` in `src/ui/docs/extractor.ferro` so component extraction continues to report all 359 Atomic Design components accurately.

## [0.6.0] - 2026-12-31

### Added

- **Streaming AI Assistant & Rich Markdown Platform (`@ferro/assistant-stream@1`):**
  - Shared streaming-safe Markdown engine (`src/ui/core/markdown.ferro`): `md_is_safe_url`, `push_markdown_inline_html`, `push_markdown_blocks_html`, `render_markdown_html` supporting headings (`#`–`####`), `**bold**`, `*italic*`, `~~strike~~`, inline code, fenced code blocks with language badge & copy button, GFM pipe tables, blockquotes, horizontal rules, ordered/unordered lists, task lists (clean check without strikethrough), safe URL gating, and streaming fence closure.
  - `@ferro/assistant-stream@1` protocol & codec (`src/ui/genui/assistant_stream.ferro`): `AssistantStreamEventKind` (11 event variants), `AssistantStreamEvent`, JSON encode/parse codec, `assistant_event_to_realtime_frame`, and `build_streaming_assistant_events`.
  - Upgraded `ToolCallCard` (`ThemeTokens` parameterized + `push_tool_call_card_html`), `MarkdownView` (delegates to shared engine + `ThemeTokens`), `ChatThread` (reasoning disclosures, inline tool traces with approval actions, inline GenUI/artifact cards, clickable citations, message actions, feedback, empty state + starters, `apply_assistant_stream_event`, `export_chat_thread_markdown`), `PromptComposer` (model/mode pickers, slash commands, removable attachments, context pressure meter, disabled reason, `ThemeTokens`), and `AssistantDock` (state-gated transcript search/export/clear, `CitationInspector`, stream status, starter prompts).
  - Token-only `emit_streaming_assistant_css()` (`src/ui/renderers/controls_css.ferro`), extended SSE event listeners in `BrowserDomJsRuntime` (`src/ui/core/js_runtime.ferro`), and full GenUI Studio streaming AI Assistant (`POST /api/chat/stream`, upgraded `POST /api/chat/send`, ReadableStream SSE client with `AbortController` Stop, multi-thread `localStorage` persistence, slash commands, attachments, citations, and message actions).
  - TDD suite `tests/assistant_streaming_markdown_tests.ferro`.
- **Component Catalog (`docs/COMPONENT_CATALOG.md`):** Deduplicated 16-category catalog spanning Infragistics, Telerik/Kendo UI, DevExpress, Syncfusion, Bryntum, AG Grid, Prime, Ant Design, MUI X, Vaadin, and major design systems, mapped to the Ferro 5-layer DAG (`ferro-ui`, peer `ferro-charts`, downstream `ferro-designer`).
- **Forms, Overlays & Navigation Components (10 single-file pure-Ferro components, theme-parameterized via `ThemeTokens` & `ControlBase`):**
  - `DropdownButton` (`src/ui/atoms/actions/dropdown_button.ferro`)
  - `PasswordInput` (`src/ui/atoms/inputs/password_input.ferro`)
  - `CheckboxGroup` (`src/ui/molecules/forms/checkbox_group.ferro`)
  - `InPlaceEditable` (`src/ui/molecules/forms/in_place_editable.ferro`)
  - `ValidationSummary` (`src/ui/molecules/forms/validation_summary.ferro`)
  - `DescriptionsList` (`src/ui/molecules/display/descriptions_list.ferro`)
  - `Popconfirm` (`src/ui/molecules/overlays/popconfirm.ferro`)
  - `BlockingLoadPanel` (`src/ui/molecules/overlays/blocking_load_panel.ferro`)
  - `FacetedFilterBar` (`src/ui/organisms/data/faceted_filter_bar.ferro`)
  - `MenuBar` (`src/ui/organisms/navigation/menu_bar.ferro`)
- **`emit_forms_overlays_nav_css()` (`src/ui/renderers/controls_css.ferro`)** token-only stylesheet (zero `#hex` literals) and TDD suite `tests/forms_overlays_nav_tests.ferro` (`ui_263`–`ui_268`).
- **Selection, Data & Navigation Components (14 single-file pure-Ferro components, theme-parameterized via `ThemeTokens` & `ControlBase`):**
  - `CurrencyUnitInput` (`src/ui/molecules/forms/currency_unit_input.ferro`)
  - `MentionInput` (`src/ui/molecules/forms/mention_input.ferro`)
  - `Cascader` (`src/ui/molecules/forms/cascader.ferro`)
  - `ReorderableListBox` (`src/ui/molecules/forms/reorderable_list_box.ferro`)
  - `EntityPicker` (`src/ui/molecules/forms/entity_picker.ferro`)
  - `RepeatableFieldArray` (`src/ui/molecules/forms/repeatable_field_array.ferro`)
  - `StandaloneCalendar` (`src/ui/molecules/forms/standalone_calendar.ferro`)
  - `ButtonGroup` (`src/ui/molecules/navigation/button_group.ferro`)
  - `CopyButton` (`src/ui/molecules/display/copy_button.ferro`)
  - `SchemaDataForm` (`src/ui/organisms/data/schema_data_form.ferro`)
  - `HierarchicalGrid` (`src/ui/organisms/data/hierarchical_grid.ferro`)
  - `ResourceList` (`src/ui/organisms/data/resource_list.ferro`)
  - `RecordCrudView` (`src/ui/organisms/composites/record_crud_view.ferro`)
  - `MegaMenu` (`src/ui/organisms/navigation/mega_menu.ferro`)
- **`emit_selection_data_nav_css()` (`src/ui/renderers/controls_css.ferro`)** token-only stylesheet (zero `#hex` literals) and TDD suite `tests/selection_data_nav_tests.ferro`.
- **Authoring, Scheduling & AI Components (12 single-file pure-Ferro components, theme-parameterized via `ThemeTokens` & `ControlBase`):**
  - `RecurrenceRuleEditor` (`src/ui/molecules/forms/recurrence_rule_editor.ferro`)
  - `InlineAiAssist` (`src/ui/molecules/forms/inline_ai_assist.ferro`)
  - `CitationInspector` (`src/ui/molecules/display/citation_inspector.ferro`)
  - `BlockEditor` (`src/ui/organisms/editors/block_editor.ferro`)
  - `DocumentProcessor` (`src/ui/organisms/editors/document_processor.ferro`)
  - `CodeEditor` (`src/ui/organisms/editors/code_editor.ferro`)
  - `MarkdownEditor` (`src/ui/organisms/editors/markdown_editor.ferro`)
  - `ReportViewer` (`src/ui/organisms/editors/report_viewer.ferro`)
  - `ResourceTimelineScheduler` (`src/ui/organisms/data/resource_timeline_scheduler.ferro`)
  - `MindMapCanvas` (`src/ui/organisms/diagrams/mind_map_canvas.ferro`)
  - `WhiteboardCanvas` (`src/ui/organisms/diagrams/whiteboard_canvas.ferro`)
  - `InteractiveTerminal` (`src/ui/organisms/workspace/interactive_terminal.ferro`)
- **`emit_authoring_scheduling_ai_css()` (`src/ui/renderers/controls_css.ferro`)** token-only stylesheet (zero `#hex` literals) and TDD suite `tests/authoring_scheduling_ai_tests.ferro`.
- **Media, Overlays & Utilities Components (16 single-file pure-Ferro components, theme-parameterized via `ThemeTokens` & `ControlBase`):**
  - `BackToTop` (`src/ui/atoms/actions/back_to_top.ferro`)
  - `BarcodeQrCode` (`src/ui/atoms/indicators/barcode_qr_code.ferro`)
  - `WatermarkLayer` (`src/ui/atoms/layout/watermark_layer.ferro`)
  - `ColorWheelArea` (`src/ui/molecules/forms/color_wheel_area.ferro`)
  - `PhoneInput` (`src/ui/molecules/forms/phone_input.ferro`)
  - `ImageLightbox` (`src/ui/molecules/display/image_lightbox.ferro`)
  - `ImageCompareSlider` (`src/ui/molecules/display/image_compare_slider.ferro`)
  - `PersonaBadge` (`src/ui/molecules/display/persona_badge.ferro`)
  - `MarqueeTicker` (`src/ui/molecules/display/marquee_ticker.ferro`)
  - `HoverPreviewCard` (`src/ui/molecules/overlays/hover_preview_card.ferro`)
  - `WaveformScrubber` (`src/ui/molecules/navigation/waveform_scrubber.ferro`)
  - `GuidedTour` (`src/ui/organisms/overlays/guided_tour.ferro`)
  - `Tearsheet` (`src/ui/organisms/overlays/tearsheet.ferro`)
  - `ActionSheet` (`src/ui/organisms/overlays/action_sheet.ferro`)
  - `MediaGallery` (`src/ui/organisms/editors/media_gallery.ferro`)
  - `ResultStatusPage` (`src/ui/organisms/composites/result_status_page.ferro`)
- **`emit_media_overlays_utilities_css()` (`src/ui/renderers/controls_css.ferro`)** token-only stylesheet (zero `#hex` literals) and TDD suite `tests/media_overlays_utilities_tests.ferro`.

## [0.5.1] - 2026-12-31

Dockable Panel & Assistant Dock Release — adopts `Helms-AI/ferro-theme@v0.3.0` (`SplitterTheme`, `AutonomyBadgeTheme`), expands `DockPosition` to `{ Left, Right, Bottom, Floating }`, adds `SplitterHandle`, `ConversationScopeBar`, `ExecutionAccessBadge`, and `AssistantDock`, upgrades `DockablePanelContainer`, and eliminates ignored `_t: ThemeTokens` across refactored split and GenUI organisms (`267/267` tests passing, `339` Atomic Design files).

### Added

- **`SplitterHandle` Atom (`src/ui/atoms/layout/splitter_handle.ferro`):** Horizontal/vertical resize sash reading `t.atoms.splitter` (`hairline`, `hover_track`, `active_accent`, `hit_target_px`, `visual_px`), with `role="separator"`, `aria-orientation`, `aria-valuenow`/`min`/`max`, `data-default-px`, `data-step-px`, `data-key-step`, `data-dblclick-reset`, XSS-escaped `data-persist-key`, `A011` bounds audit, and zero-copy `push_splitter_handle_html`.
- **`ConversationScopeBar` Molecule (`src/ui/molecules/navigation/conversation_scope_bar.ferro`):** `Project (<name>)` vs `Global (No Project)` scope toggle, thread picker, `+ New Thread`, and `All | Assistant | MCP` filter with zero-copy `push_conv_scope_bar_html`.
- **`ExecutionAccessBadge` Molecule (`src/ui/molecules/display/execution_access_badge.ferro`):** `Read-Only` / `Workspace` / `Unrestricted` badge reading `t.atoms.autonomy_badge` with visually distinct Settings trigger button and zero-copy `push_exec_access_badge_html`.
- **`AssistantDock` Organism (`src/ui/organisms/genui/assistant_dock.ferro`):** Composes `DockablePanelContainer`, `SplitterHandle`, `ConversationScopeBar`, `ChatThread`, `PromptComposer`, `ExecutionAccessBadge`, and `EdgeTabHandle` (`ui_262` median `17.9 us` CI / `19.3 us` local).
- **`emit_dock_assistant_css()` (`src/ui/renderers/controls_css.ferro`)** and regression suite `tests/dock_splitter_assistant_tests.ferro` (`ui_257`–`ui_262`).

### Changed

- **Expanded `DockPosition` (`src/ui/core/base.ferro`, `src/ui/renderers/contract.ferro`):** Added `Left` and `Floating` alongside `Right` and `Bottom`, with `dock_position_str` and exhaustive `HtmlCssRenderer` dock classes (`ui-inspector-left`, `ui-inspector-right`, `ui-inspector`, `ui-inspector-floating`).
- **Upgraded `DockablePanelContainer` (`src/ui/organisms/workspace/dockable_panel_container.ferro`):** Added `pinned` (distinct from `policy.locked`), `resizable`, `collapsed`, `size_px`, `min_px`, `max_px`, `default_px`, `persist_key`, inward `SplitterHandle`, header dock-edge (`Left | Right | Bottom`) controls disabled when locked, pin/unpin toggle, and collapse-to-`EdgeTabHandle`, plus zero-copy `push_dockable_panel_html`.
- **Full `ThemeTokens` parameterization & `SplitterHandle` composition:** Refactored `ResizableSplitPane`, `SplitterStack3`, and `DockSplitTree` to compose `SplitterHandle` and read `ThemeTokens`; updated `ChatThread` (adding `push_chat_thread_html`) and `AiAssistPromptView` to read `ThemeTokens` across HTML and ANSI TUI output (zero ignored `_t: ThemeTokens`).
- **Upstream `Helms-AI/ferro-theme@v0.3.0` adoption:** Bumped `.github/workflows/ferro.yml` `deps` to `Helms-AI/ferro-theme@v0.3.0`, registered `splitter_handle.ferro` in `examples/studio/plugger.lock`, and updated `run_theme_tck` gate assertions in `atomic_audit_tests.ferro`, `design_system_controls_tests.ferro`, and `theme_tests.ferro` from `9` to `12` WCAG checks.

## [0.5.0] - 2026-12-30

Enterprise Atomic Design Architecture & Standalone `@ferro/theme@2` Integration — strictly 1 component per `.ferro` file across 315 pure-Ferro source files, zero cycles, full `AtomThemeOverride` parameterization on `ControlBase`, 12 new foundational atoms, 2 new reusable templates, 9 standalone `UiPage` views, and mechanical `ferro-architect audit-atomic` CI enforcement.

### Added

- **Standalone Layer 0 Theme Engine (`Helms-AI/ferro-theme@v0.1.0`, `@ferro/theme@2`):**
  - Wired `../ferro-theme/src/theme` in `workspace.ferro` and deleted legacy inline `theme.ferro`, `themes.ferro`, `theme_tck.ferro`, and `layout_tokens.ferro` — zero duplicated `Rgb`, WCAG, `DensityStrategy`, or `SafeAreaTokens` definitions.
  - Replaced org-branded built-in presets with 7 brand-neutral themes (`ferro`, `ferro-light`, `obsidian`, `paper`, `cobalt`, `cobalt-light`, `high-contrast`); custom company/org themes plug in cleanly externally via `ThemeProvider` and `ThemePatch`.
- **Per-Instance Atom Theme Parameterization (`src/ui/core/base.ferro`):**
  - Extended `ControlBase` with `pub theme: AtomThemeOverride` and fluent helpers (`with_theme_override`, `with_bg`, `with_fg`, `with_border_color`, `with_accent`, `with_radius`, `with_border_width`, `with_padding`, `with_font_size`, `with_font_weight`, `with_focus_ring`).
  - Emits scoped inline CSS custom-property overrides, serializes `theme_override` into SwiftUI IR JSON, and enforces WCAG 2.1 AA override contrast via `audit_control_base_theme` (`A010`).
- **12 Foundational Atoms & 20 Precision Components (`src/ui/atoms/`, `src/ui/molecules/`, `src/ui/organisms/workspace/`, `src/ui/templates/`):**
  - Foundational atoms: `IconButton`, `LinkButton`, `ToggleButton`, `Heading`, `CodeText`, `Label`, `RadioButton`, `ColorSwatch`, `DotIndicator`, `Avatar`, `Spacer`, `Surface`.
  - Precision atoms: `TelemetryCell`, `StateGlyph`, `MonoDiffStat`, `MiddleTruncatePath`, `RulerAxis`, `ByteCell`, `HunkCell`, `ReserveTickBar`, `EdgeTabHandle`, `ZoneLockIndicator`.
  - Precision molecules & workspace hosts: `StudioTitleBar`, `NestedTabBar`, `ContextPressureRibbon`, `CommandBlockGutter`, `CheckpointScrubber`, `QuotaBurnGauge`, `ChordLegendRail`, `DockablePanelContainer`, `CockpitHostTemplate`, `MultiWindowHostTemplate`.
- **2 New Reusable Templates & 9 Standalone Pages (`src/ui/templates/`, `src/ui/pages/`):**
  - Added `ConsoleMonitorTemplate` (`console_monitor.ferro`) and `CatalogExplorerTemplate` (`catalog_explorer.ferro`).
  - Added `UiPage` contract + `render_page_pipeline` (`pages/contract.ferro`) and 9 standalone pages (`WorkbenchPage`, `DashboardPage`, `SettingsPage`, `AssistantPage`, `WizardPage`, `MasterDetailPage`, `ControlsGalleryPage`, `ThemeWorkbenchPage`, `DesignSpecimenPage`).

### Changed

- **Strict 1-Component-Per-File Atomic Design Layout:** Reorganized `src/ui/` into `core/`, `atoms/`, `molecules/`, `organisms/`, `templates/`, `pages/`, `sys_controls/`, `genui/`, and `renderers/`, deleting all legacy bundled `controls/`, `containers/`, `layout_milestone_*`, and `templates/catalog.ferro` files.
- **CI & Governance:** Upgraded `.github/workflows/ferro.yml` to `Helms-AI/ferro-workflows@v1.2.0` (`ferro-version: "0.3.0"`, `deps: "Helms-AI/ferro-theme@v0.1.0"`, `atomic-guard: true`, `architect-version: "0.5.0"`) and synced locked `ferro-hub` rules.

## [0.4.0] - 2026-12-30

Full Enterprise UI Control Suite & 96 Framing Primitives — 22 control modules, 170 structs, 12 Studio views under strict CSP (`script-src 'none'`, `0` `<script>` tags), `ui_11` standalone workbench at `155,824 B`, and `256/256` pure-Ferro TDD tests passing.

### Added

- **96 Application-Framing & Layout Container Primitives (`src/ui/containers/`):**
  - Complete zero-vtable framing library spanning 32 segregated container modules (`layouts`, `app_framing`, `advanced_framing`, `page_framing`, `workspace_framing`, `spatial_framing`, `layout_shells`, `pro_shells`, `enterprise_shells`, `stage_framing`, `workspace_layouts`, `layout_polish`, `pro_layouts`, `layout_composer`, `app_shells_pro`, `layout_frames_pro`, `master_frames`, `adaptive_containers`, `layout_milestone`, `workspace_grids`, `pro_workspace`, `enterprise_frames`, `workspace_shells`, `desktop_frames`, `pro_containers`, and `layout_milestone_72` through `layout_milestone_96`).
  - Container-query (`@container inline-size`) responsive collapse, true-docking drawers and inspectors, zero z-layer collisions, and sub-microsecond median render budgets.
- **Enterprise UI Controls Suite — Waves P1–P7 (`src/ui/controls/`):**
  - **Wave P1 (`enterprise_grid_suite.ferro`):** `SpreadsheetGrid`, `GanttChartPanel`, `FilterExpressionBuilder`, `PagerControl`.
  - **Wave P2 (`enterprise_inputs_pro.ferro`):** `DateRangePicker`, `DateTimePicker`, `TimeDurationPicker`, `MaskedTextField`, `OtpCodeInput`.
  - **Wave P3 (`enterprise_selectors.ferro`):** `MultiColumnComboBox`, `DropDownTree`, `RangeSlider`, `ColorGradientPicker`, `SwitchToggleGroup`.
  - **Wave P4 (`enterprise_documents_media.ferro`):** `FileManagerExplorer`, `PdfDocumentViewer`, `SignaturePad`, `ImageEditorStage`, `MediaPlayerControl`.
  - **Wave P5 (`enterprise_diagrams_boards.ferro`):** `DiagramFlowCanvas`, `OrgChartView`, `TaskBoardView`, `TileLayoutGrid`.
  - **Wave P6 (`enterprise_nav_chrome.ferro`):** `AppBarHeader`, `BottomNavBar`, `FloatingActionMenu`, `PanelBarNav`, `ScrollViewCarousel`, `ContextMenuSurface`.
  - **Wave P7 (`enterprise_overlays_feedback.ferro`):** `DraggableWindowHost`, `PopoverTooltipHost`, `ChunkProgressBar`, `AiAssistPromptView`, `SpeechVoiceInputBar`.
- **Ferro Studio 12-View Reference App (`examples/studio/main.ferro`):**
  - Embeds the entire control and framing catalog across 12 pure-CSS tabs (`Workbench`, `Dashboard`, `Settings`, `Assistant`, `Wizard`, `Master-Detail`, `Controls`, `Data`, `Nav & Overlays`, `Forms`, `Enterprise Pro`, `Composites`) with `0` `<script>` tags and `0` audit violations (`--mode audit`).

### Changed

- **Token & Flex Layout Hardening:** Enforced canonical `--ui-accent` tokens across all control modules, added horizontal `.ui-stack > .ui-custom { flex: 1 1 0; min-width: 0 }` and root `width: 100%; flex: 1 1 0; min-width: 0; box-sizing: border-box` guards to prevent flex-sliver collapse, replaced `overflow-wrap: anywhere` with `overflow-wrap: break-word`, and enforced explicit `[hidden] { display: none }` on all toggleable panes.
- **Verification & Budgets:** Expanded test coverage from `37` to `256` deterministic pure-Ferro tests (`256/256` green CI), maintaining standalone `ui_11` workbench at `155,824 B` (`<= 158,720 B`) and sub-`25 µs` render gates across all waves.

## [0.3.0] - 2026-12-29

Cross-platform pixel-perfect UI Templates (`@ferro/template@1`), declarative OS System Controls (`@ferro/sys-controls@1`), GoF Flyweight + Template Method architecture, and EIP diff/routing — 100% pure Ferro, zero vtables, `37/37` TDD tests passing.

### Added

- **Declarative System Controls & `UiDocument` (`@ferro/sys-controls@1` — `src/ui/sys_controls.ferro`, `src/ui/sys_eip.ferro`, `src/ui/sys_controls_tck.ferro`):**
  - `WindowChrome` (`Standard`/`Unified`/`Frameless`, vibrancy, icon token), composite `SystemMenuBar` (`SystemMenuNode`), `SystemTray`, `FileDialog`, `ContextMenu`, `SafeAreaTokens` (`macos` `78px` left / `windows` `138px` right / `linux` / `web` / `mobile`), `SystemEffect`, and 9 typed `UiAction` response variants (`src/ui/mvu.ferro`).
  - GoF Abstract Factory (`OsSystemControlFactory` for macOS, Windows, Linux, Web) and fail-closed Builders (`UiDocumentBuilder`, `MenuBarBuilder`, `FileDialogBuilder`).
  - EIP `SysEnvelope` (`schema_version: 1`), Content-Based `DocumentRouter` (`route_document`), idempotent `SysControlDiffVisitor` (deterministic NDJSON diff), `DeadLetterSink`, and executable `run_sys_controls_tck`.
- **Pixel-Perfect Layout Engine, Flyweights & Audit `A007`–`A009` (`src/ui/layout_tokens.ferro`, `src/ui/audit.ferro`, `src/ui/renderers.ferro`):**
  - Zero-vtable `DensityStrategy` (`Compact` `28px`, `Comfortable` `34px`, `Touch` `40px`), `SafeAreaTokens` CSS custom-property injection (`--os-inset-top/left/right/bottom`), deterministic `appearance: none` Atom stylesheet (`tabular-nums`, `:focus-visible`, custom scrollbars, inline SVG dropdown chevron `▾`), and GoF Flyweights (`TokenSheetFlyweight` + `IconFlyweight` `<symbol>` dedup).
  - `UiAuditVisitor` rules `A007` (titlebar safe-area clearance, `audit_document` ~52 ns), `A008` (SplitPane compact viewport budget), and `A009` (accessible labels on icon-only controls).
- **6 Official Composable Templates & Multi-Template Showcase (`src/ui/templates/pipeline.ferro`, `src/ui/templates/catalog.ferro`, `examples/showcase/main.ferro`):**
  - GoF Template Method `run_template_pipeline` (`resolve_tokens -> build_shell -> mount_slots -> inject_safe_area -> decorate -> audit_ui -> diff_sys_controls + render`) and 4 zero-fork customization seams (`ThemeProvider`/`DensityStrategy`, `ExtensionRegistry` named slots, `TemplateDecorator`, `UiRenderer`/`OsSystemControlFactory`).
  - `WorkbenchTemplate`, `DashboardTemplate`, `SettingsTemplate`, `AssistantTemplate` (embedded `@ferro/genui@1` A2UI/OpenUI surface), `WizardTemplate`, and `MasterDetailTemplate` (~2.4 µs HTML render, `0` Anti-AI-Slop violations).
  - Standalone `examples/showcase/main.ferro` verified pixel-identical across macOS `WKWebView` and Linux ARM64 Chromium (`--audit`: `6` templates, `0` violations).
- **Additional Atoms & Renderer Optimizations (merged from `main` PR #12):**
  - `UiPicker`, `UiProgress`, `font_display` theme token, and SwiftUI IR codegen speedup.

### Changed

- **Visual Parity & HTML5 Polish:** Fixed Showcase CSS cascade order so `SafeAreaTokens` padding clears the `78px` macOS traffic-light inset cleanly, scoped `MetricCard` `flex: 1` to horizontal `.ui-stack` rows, aligned `.sc-tab` icons, and injected Flyweight `<style>` before `</head>` (PR #20).
- **CI & Governance:** Adopted centralized `Helms-AI/ferro-workflows` (`ferro.yml`, PR #16) and Rulebook `ferro-hub` (`bc6a538`).

## [0.2.0] — 2026-12-28

Pluggable Generative UI (`@ferro/genui@1`), 5 new pluggable UI seams, and multi-backend local AI LLM transport (`@ferro/llm-transport@1`) — 100% pure Ferro, zero vtables, `27/27` TDD tests passing.

### Added

- **Pluggable Generative UI (`@ferro/genui@1` — `src/ui/genui.ferro`, `src/ui/genui_a2ui.ferro`, `src/ui/genui_openui.ferro`, `src/ui/genui_tck.ferro`):**
  - Zero-vtable `GenUiProtocol` trait, canonical EIP data model (`GenUiPatch`, `GenUiComponent`, `GenUiBoundValue`, `GenUiSurfaceStore`), reactive `/path` data binding, cycle-safe fail-closed allowlisted materializer, and automated `UiAuditVisitor` Anti-AI-Slop firewall.
  - Concrete protocol adapters: **`A2UiProtocol`** (`a2ui/0.9`) and **`OpenUiProtocol`** (`openui/1.0`) plus executable `run_genui_tck<P: GenUiProtocol>`.
- **5 Pluggable UI Seams (`src/ui/icons.ferro`, `src/ui/state_store.ferro`, `src/ui/i18n.ferro`, `src/ui/keymap_motion.ferro`, `src/ui/seams_tck.ferro`):**
  - **`@ferro/icons@1`:** `IconProvider` trait + `SvgInlineIcons` (10 canonical inline `<svg>` icons), `SfSymbolsIcons` (Apple SF Symbols), `AsciiAnsiIcons` (SSH/TUI glyphs), and `run_icon_tck`.
  - **`@ferro/state-store@1`:** `StateStore` trait + `MemoryStateStore`, `JsonlFileStateStore` (disk JSONL append/replay + compaction), `EdgeKvStateStore` (`wasm32`/Cloudflare KV adapter), and `run_state_store_tck`.
  - **`@ferro/i18n@1`:** `TextDir` (`Ltr`/`Rtl`), `LocaleProvider` trait + `EnUsLocale`, `JaJpLocale`, `ArSaRtlLocale`, `resolve_locale_by_id`, `run_i18n_tck`, and `dir="ltr"`/`dir="rtl"` wired into `HtmlCssRenderer` and `SwiftUiIrRenderer`.
  - **`@ferro/keymap@1` & `@ferro/motion@1`:** `KeymapProvider` (`MacOsKeymap`, `WindowsKeymap`, `VimKeymap`), `MotionProvider` (`CrispMotion`, `ReducedMotion` zero-duration `0ms` CSS), and `run_keymap_motion_tck`.
- **Pluggable Local AI LLM Transport (`@ferro/llm-transport@1` — `src/ui/llm_transport.ferro`):**
  - Zero-vtable `LlmTransport` trait, `LlmPromptRequest`, `extract_jsonl_frames`, and end-to-end `run_prompt_to_genui<L: LlmTransport, P: GenUiProtocol>`.
  - Concrete providers: **`OllamaHttpTransport`** (live local Ollama HTTP), **`AppleFoundationModelsTransport`** (macOS 26+ on-device `FoundationModels.framework` with `.mock`/`.unavailable`), **`AcpHarnessTransport`** (local CLI harness detection via `~/.config/harness-detection/registry.json` + ACP/CLI fallback with `.scripted`), **`AutoLocalLlmTransport`** (GoF Chain of Responsibility `ollama-http` → `apple-foundation-models` → `acp-harness` → `replay`), **`OpenAiSseTransport`**, and **`ReplayLlmTransport`**.
- **Upgraded Interactive Workbench (`examples/workbench/main.ferro`):**
  - Wired `--prompt`, `--llm ollama|apple-fm|acp|auto|replay`, `--model`, `--genui a2ui|openui`, `--catalog a2ui|openui`, `--locale en-US|ja-JP|ar-SA`, `--reduced-motion`, and inline SVG/ASCII icons.

## [0.1.0] — 2026-12-28

First public release of **Ferro UI** — a pluggable, themeable, zero-React, zero-Node, performance-first cross-platform UI framework written in 100% pure Ferro on top of `Helms-AI/ferro` (`v0.2.0`) and `Helms-AI/ferro-plugger`.

### Added

- **Pluggable Theme Engine (`@ferro/theme@1` — `src/ui/theme.ferro`, `src/ui/themes.ferro`, `src/ui/theme_tck.ferro`):**
  - `@derive(Copy) Rgb`, `rgb_to_hex`, exact WCAG 2.1 relative luminance & contrast ratio math (`wcag_contrast_x100`, zero `libm`), 24-bit TrueColor ANSI helpers, CSS custom-property emitter (`emit_theme_css_vars`), zero-vtable `ThemeProvider` trait, and executable `run_theme_tck<T: ThemeProvider>`.
  - **6 Built-In WCAG-Verified Themes:**
    - `FerroTheme` (`"ferro"`, default — Forged Iron `#0B0D12`/`#131720` + Glowing Ferrous Heme Crimson `#DC2626`, `4.83:1` AA)
    - `FerroLightTheme` (`"ferro-light"`, Brushed Steel Light + Deep Oxblood Heme `#B91C1C`, `6.52:1` AA)
    - `ObsidianTheme` (`"obsidian"`, dark workbench)
    - `PaperTheme` (`"paper"`, crisp light)
    - `HelmsTheme` (`"helms"`, Helms AI brand dark)
    - `HighContrastTheme` (`"high-contrast"`, WCAG 2.1 AAA `>= 7.0:1`)
  - Runtime Strategy switcher `resolve_theme_by_id`.
- **Ferro Brand Icon Bundle (`assets/icons/`):**
  - Forged brushed-iron + ferrous heme-crimson master app icon (`Ferro.icns`, `ferro-icon-1024.png`, `ferro-icon-512.png`, `ferro-icon-192.png`, `ferro-favicon-32.png`) and modular grid brand mark (`ferro-ui-mark-512.png`).
- **Atomic Design Composite Tree & Builder (`src/ui/nodes.ferro`, `src/ui/builder.ferro`):**
  - Typed zero-vtable Atoms (`UiText`, `UiButton`, `UiBadge`, `UiInput`, `UiToggle`, `UiDivider`), Molecules (`FormField`, `MetricCard`, `ListRow`, `Toolbar`, `StatusBanner`), Organisms (`SplitPane`, `SidebarNav`, `DataTable`, `InspectorPanel`, `ModalDialog`), and `AppShellTemplate` + fluent `AppShellBuilder`.
- **Automated Anti-AI-Slop Static Auditor (`src/ui/audit.ferro`):**
  - Single-pass GoF `UiAuditVisitor` (`179–265 ns` median) enforcing `A001` (`<= 2` badges/row), `A002` (`<= 1` primary CTA/surface), `A003` (persistent labels & `<= 40`-char placeholders), `A004` (`<= 2` stacked toolbars), `A005` (`SplitPane.min_center_width >= 480`), and `A006` (no dead pagination when `total_pages <= 1`).
- **MVU + EIP Event Spine (`src/ui/mvu.ferro`):**
  - Canonical `UiAction`, `UiEnvelope` (with correlation ID & timestamp), and Pub-Sub `UiEventBus`.
- **Full User & Plugin Extensibility Seams (`src/ui/extensions.ferro`):**
  - `UiNode.Custom` open node variant, zero-vtable `CustomControl` (`@ferro/ui-control@1`), GoF `NodeDecorator` (extend built-in controls without forking), WCAG-verified `ThemePatch` (`apply_theme_patch`), and priority-ordered `ExtensionRegistry` supporting named contribution slots (`sidebar.footer`, `toolbar.leading`, `toolbar.trailing`, `inspector.extra`, `status.bar`).
- **3 Pluggable `@ferro/renderer@1` Providers (`src/ui/renderers.ferro`):**
  - `HtmlCssRenderer` (`"html-css"` — **`2.5–3.8 µs`** full Workbench render, XSS-safe, embeds all 6 `[data-ferro-theme]` token sheets + live client-side theme switcher).
  - `TuiAnsiRenderer` (`"tui-ansi"` — 24-bit TrueColor ANSI terminal layout rendering the exact same `AppShellTemplate` + `CustomControl` text fallbacks).
  - `SwiftUiIrRenderer` (`"swiftui-ir"` — strict RFC 8259 JSON UI IR `schema_version: 1` for native SwiftUI / WinUI 3 / mobile hosts).
- **Interactive Ferro UI Workbench (`examples/workbench/main.ferro`):**
  - **`67.2 KB`** native ARM64 binary built in **`269–380 ms`**, showcasing all 6 themes, Atomic components, `SparklineControl` (`CustomControl` in `toolbar.trailing`), `ActionLabelDecorator` (`NodeDecorator`), and `--renderer html|tui|swiftui-ir` / `--theme` / `--audit` / `--out`.
- **GitFlow & SemVer CI (`.github/workflows/ci.yml`):**
  - Protected `main` and `develop` branches, automated SemVer lockstep verification (`VERSION` == `src/ui/version.ferro` == `CHANGELOG.md`), and `11/11` TDD tests passing on `macos-15` CI with Ferro `v0.2.0`.
