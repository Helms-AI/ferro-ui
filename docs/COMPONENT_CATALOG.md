# UI Component Catalog (`ferro-ui`)

Deduplicated master catalog of UI components across **Infragistics** (Ignite UI / Ultimate UI), **Telerik / Kendo UI**, **DevExpress / DevExtreme**, **Syncfusion** (Essential Studio / EJ2), **Bryntum**, **AG Grid / Handsontable**, **Prime**, **Ant Design**, **MUI X**, **Vaadin**, and major design systems (**Fluent 2**, **IBM Carbon**, **Adobe Spectrum**, **Shopify Polaris**, **Radix / React Aria**).

Every canonical component appears **once** (vendor aliases merged) and maps strictly to the Ferro 5-layer acyclic UI DAG:

- **Layer 1A — `Helms-AI/ferro-ui`** (Categories 1–14): Atomic Design tree under `src/ui/` (1 component per `.ferro` file).
- **Layer 1B — `Helms-AI/ferro-charts`** (Category 15): Strict peer library; composes into `ferro-ui` via `UiNode.Custom` + `ExtensionRegistry` (zero cross-imports).
- **Layer 2 — `Helms-AI/ferro-designer`** (Category 16): Downstream visual studio & authoring layer.

Baseline: `v0.5.1` (`4ccbbb3`) + **Forms, Overlays & Navigation** (10) + **Selection, Data & Navigation** (14) + **Authoring, Scheduling & AI** (12) + **Media, Overlays & Utilities** (16).

---

## Summary Snapshot

| Owning Layer | Total Canonical Rows | Built | Partial / Companion | Remaining To Build |
| :--- | :---: | :---: | :---: | :---: |
| **Layer 1A — `ferro-ui`** (Categories 1–14) | **164** | **163** *(all 52 domain additions built)* | **1** *(`FAB & Speed Dial`)* | **0** |
| **Layer 1B — `ferro-charts`** (Category 15) | **12** | — *(peer repo)* | — | *(track in `ferro-charts`)* |
| **Layer 2 — `ferro-designer`** (Category 16) | **4** | — *(downstream)* | — | *(track in `ferro-designer`)* |

---

## 1. Actions & Commands (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Button** | Atom | Button, ProgressButton (All vendors) | Built (`src/ui/atoms/actions/button.ferro`) |
| **Icon Button** | Atom | IconButton, ActionButton (Infragistics, Spectrum, MUI) | Built (`src/ui/atoms/actions/icon_button.ferro`) |
| **Link Button** | Atom | Link, ActionLink (Fluent, Polaris, Ant) | Built (`src/ui/atoms/actions/link_button.ferro`) |
| **Toggle Button** | Atom | ToggleButton (Telerik, Syncfusion, MUI) | Built (`src/ui/atoms/actions/toggle_button.ferro`) |
| **Split Button** | Atom | SplitButton (Telerik, Syncfusion, Prime, Fluent) | Built (`src/ui/atoms/actions/split_button.ferro`) |
| **Dropdown Button** | Atom | DropDownButton, MenuButton (Kendo, Syncfusion, DevExtreme) | Built (Forms, Overlays & Navigation — `src/ui/atoms/actions/dropdown_button.ferro`) |
| **Button Group** | Molecule | ButtonGroup, ActionGroup (Infragistics, Telerik, Syncfusion, Spectrum) | Built (Selection, Data & Navigation — `src/ui/molecules/navigation/button_group.ferro`) |
| **Copy / Clipboard Button** | Molecule | CopyButton, CodeSnippet copy (Carbon, Ant, Polaris) | Built (Selection, Data & Navigation — `src/ui/molecules/display/copy_button.ferro`) |
| **FAB & Speed Dial** | Molecule | FloatingActionButton, FloatButton, SpeedDial (Telerik, Syncfusion, MUI, Ant, Prime) | Partial (`src/ui/molecules/overlays/floating_action_menu.ferro`) |
| **Command Bar / Toolbar** | Molecule | CommandBar, ToolBar (Fluent, Kendo, DevExpress, Syncfusion) | Built (`src/ui/molecules/navigation/command_bar.ferro`, `toolbar.ferro`) |

## 2. Text, Numeric & Boolean Inputs (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Text Input** | Atom | TextBox, InputGroup, InputText (All vendors) | Built (`src/ui/atoms/inputs/text_field.ferro`) |
| **Password Input** | Atom | PasswordBox, Input.Password (Telerik, Syncfusion, Prime, Ant) | Built (Forms, Overlays & Navigation — `src/ui/atoms/inputs/password_input.ferro`) |
| **Text Area** | Atom | TextArea, MultilineTextBox (All vendors) | Built (`src/ui/atoms/inputs/text_area.ferro`) |
| **Masked Text Input** | Atom | MaskedTextBox, InputMask (Telerik, Syncfusion, Infragistics, Prime) | Built (`src/ui/atoms/inputs/masked_text_field.ferro`) |
| **Numeric Input** | Atom | NumericTextBox, NumberBox, SpinEdit (All vendors) | Built (`src/ui/atoms/inputs/numeric_input.ferro`) |
| **Currency / Unit Input** | Molecule | CurrencyEditor, Quantity/Unit Field (Infragistics, DevExpress, Polaris) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/currency_unit_input.ferro`) |
| **Phone / Dial-Code Input** | Molecule | International Phone Input (Syncfusion, Prime, Polaris) | Built (Media, Overlays & Utilities — `src/ui/molecules/forms/phone_input.ferro`) |
| **OTP / PIN Code Input** | Molecule | InputOTP, OTPInput (Telerik, Syncfusion, Ant, Prime) | Built (`src/ui/molecules/forms/otp_code_input.ferro`) |
| **Checkbox** | Atom | CheckBox (All vendors) | Built (`src/ui/atoms/inputs/checkbox.ferro`) |
| **Checkbox Group** | Molecule | Tri-state CheckBoxGroup (All vendors) | Built (Forms, Overlays & Navigation — `src/ui/molecules/forms/checkbox_group.ferro`) |
| **Radio Button & Radio Group** | Atom / Mol | RadioButton, RadioGroup (All vendors) | Built (`src/ui/atoms/inputs/radio_button.ferro`, `src/ui/molecules/forms/radio_group.ferro`) |
| **Toggle Switch & Switch Group** | Atom / Mol | Switch, Toggle (All vendors) | Built (`src/ui/atoms/inputs/toggle.ferro`, `src/ui/molecules/forms/switch_toggle_group.ferro`) |
| **Slider** | Atom | Slider, TrackBar (All vendors) | Built (`src/ui/atoms/inputs/slider.ferro`) |
| **Range Slider** | Atom | RangeSlider (Infragistics, Telerik, DevExpress, Syncfusion) | Built (`src/ui/atoms/inputs/range_slider.ferro`) |
| **Rating** | Atom | Rating, Rate (Telerik, Syncfusion, Ant, Prime, MUI) | Built (`src/ui/atoms/inputs/rating.ferro`) |
| **In-Place Editable Field** | Molecule | InplaceEditor, InlineEdit (Syncfusion, Prime, Ant) | Built (Forms, Overlays & Navigation — `src/ui/molecules/forms/in_place_editable.ferro`) |
| **Mention / Trigger Input** | Molecule | Mention, Mentions (Syncfusion, Ant, Prime, Telerik) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/mention_input.ferro`) |
| **Speech-to-Text Input** | Molecule | SpeechToText (Syncfusion, Telerik) | Built (`src/ui/molecules/forms/speech_voice_input_bar.ferro`) |

## 3. Selection, Pickers & Form Architecture (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Select / DropDownList** | Molecule | Select, SelectBox, DropDownList (All vendors) | Built (`src/ui/molecules/forms/picker.ferro`) |
| **ComboBox / AutoComplete** | Molecule | ComboBox, AutoComplete, SimpleCombo (All vendors) | Built (`src/ui/molecules/forms/combo_box.ferro`) |
| **MultiSelect / TagBox** | Molecule | MultiSelect, TagBox, ChipInput (All vendors) | Built (`src/ui/molecules/forms/chip_input.ferro`, `tag_picker.ferro`) |
| **Multi-Column ComboBox** | Molecule | MultiColumnComboBox, GridLookUpEdit (Telerik, Syncfusion, DevExpress, Infragistics) | Built (`src/ui/molecules/forms/multi_column_combo_box.ferro`) |
| **DropDown Tree / TreeSelect** | Molecule | DropDownTree, TreeSelect (Kendo, Syncfusion, Ant, Prime) | Built (`src/ui/molecules/forms/drop_down_tree.ferro`) |
| **Cascader** | Molecule | Cascader, CascadeSelect (Ant, Prime) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/cascader.ferro`) |
| **ListBox / Reorderable OrderList** | Molecule | ListBox, OrderList, CheckedListBox (Syncfusion, Prime, Telerik, DevExpress) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/reorderable_list_box.ferro`) |
| **Dual-List Transfer / PickList** | Organism | Transfer, PickList, ListBox Transfer (Ant, Prime, Kendo, DevExpress) | Built (`src/ui/organisms/data/dual_list_transfer.ferro`) |
| **People / Entity Picker** | Molecule | PeoplePicker, Assignee Selector (Fluent 2, Polaris) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/entity_picker.ferro`) |
| **Segmented Control** | Molecule | Segmented, ContentSwitcher, SelectButton (Ant, Carbon, Prime, SwiftUI) | Built (`src/ui/molecules/forms/segmented_control.ferro`) |
| **Color Picker & Gradient Picker** | Molecule | ColorPicker, ColorPalette, ColorGradient (Telerik, Syncfusion, DevExpress, Ant) | Built (`src/ui/molecules/forms/color_picker.ferro`, `color_gradient_picker.ferro`) |
| **Color Wheel & 2D Color Area** | Molecule | ColorWheel, ColorArea, ColorSlider (Adobe Spectrum, DevExpress) | Built (Media, Overlays & Utilities — `src/ui/molecules/forms/color_wheel_area.ferro`) |
| **File Upload & Drop Zone** | Molecule | FileUploader, Upload, FileSelect (All vendors) | Built (`src/ui/molecules/forms/file_drop_zone.ferro`) |
| **Signature Pad** | Organism | Signature, SignaturePad (Telerik, Syncfusion, DevExpress) | Built (`src/ui/organisms/editors/signature_pad.ferro`) |
| **Form Field & Section Wrapper** | Molecule | FormField, FormItem, FormSection (All vendors) | Built (`src/ui/molecules/forms/form_field.ferro`, `src/ui/molecules/layout/form_section.ferro`) |
| **Schema-Driven DataForm** | Organism | dxForm, DataForm, FormLayout (DevExpress, Telerik, Syncfusion) | Built (Selection, Data & Navigation — `src/ui/organisms/data/schema_data_form.ferro`) |
| **Validation Summary** | Molecule | ValidationSummary, ErrorSummary (DevExtreme, Telerik, Polaris) | Built (Forms, Overlays & Navigation — `src/ui/molecules/forms/validation_summary.ferro`) |
| **Repeatable Field Array** | Molecule | Form.List, Dynamic Field Rows (Ant, Polaris) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/repeatable_field_array.ferro`) |

## 4. Date, Time & Scheduling (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Standalone Calendar** | Molecule | Calendar, MultiViewCalendar (All vendors) | Built (Selection, Data & Navigation — `src/ui/molecules/forms/standalone_calendar.ferro`) |
| **Date Picker** | Molecule | DatePicker, DateBox (All vendors) | Built (`src/ui/molecules/forms/date_picker.ferro`) |
| **Time Picker** | Molecule | TimePicker, ClockPicker (All vendors) | Built (`src/ui/molecules/forms/time_picker.ferro`) |
| **Date-Time Picker** | Molecule | DateTimePicker (All vendors) | Built (`src/ui/molecules/forms/date_time_picker.ferro`) |
| **Date Range Picker** | Molecule | DateRangePicker (Telerik, Syncfusion, DevExpress, MUI X, Ant) | Built (`src/ui/molecules/forms/date_range_picker.ferro`) |
| **Time Duration Picker** | Molecule | TimeDurationPicker, TimeSpanEditor (Telerik, DevExpress) | Built (`src/ui/molecules/forms/time_duration_picker.ferro`) |
| **Event Scheduler** | Organism | Scheduler, Calendar Suite (Telerik, DevExpress, Syncfusion, Bryntum, MUI X) | Built (`src/ui/organisms/data/calendar_scheduler.ferro`) |
| **Resource Timeline Scheduler** | Organism | Scheduler Timeline, Resource Timeline Grid (Bryntum, Syncfusion, DevExpress) | Built (Authoring, Scheduling & AI — `src/ui/organisms/data/resource_timeline_scheduler.ferro`) |
| **Gantt Chart** | Organism | Gantt, RadGanttView, dxGantt (Telerik, DevExpress, Syncfusion, Infragistics, Bryntum) | Built (`src/ui/organisms/data/gantt_chart_panel.ferro`) |
| **Recurrence / Cron Rule Editor** | Molecule | RecurrenceEditor, CronBuilder (Syncfusion, Telerik, DevExpress) | Built (Authoring, Scheduling & AI — `src/ui/molecules/forms/recurrence_rule_editor.ferro`) |

## 5. Data Grids, Tables & Structured Data Management (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Data Table (Lightweight)** | Organism | Table, Grid Lite, SimpleTable (Infragistics, Ant, Carbon, Polaris) | Built (`src/ui/organisms/data/data_table.ferro`) |
| **Full Data Grid** | Organism | DataGrid, AG Grid, GridView (All vendors) | Built (`src/ui/organisms/data/data_grid.ferro`) |
| **Hierarchical / Master-Detail Grid** | Organism | HierarchicalGrid, MasterDetailGrid (Infragistics, Telerik, DevExpress, AG Grid) | Built (Selection, Data & Navigation — `src/ui/organisms/data/hierarchical_grid.ferro`) |
| **Tree Grid / TreeList** | Organism | TreeGrid, TreeList (Infragistics, Telerik, DevExpress, Syncfusion, AG Grid) | Built (`src/ui/organisms/data/tree_list.ferro`) |
| **OLAP Pivot Grid** | Organism | PivotGrid, PivotTable, PivotView (Infragistics, Telerik, DevExpress, Syncfusion, AG Grid) | Built (`src/ui/organisms/data/pivot_table.ferro`) |
| **Spreadsheet** | Organism | Spreadsheet, Workbook Grid (Infragistics, Telerik, DevExpress, Syncfusion, Handsontable) | Built (`src/ui/organisms/data/spreadsheet_grid.ferro`) |
| **Property Grid** | Organism | PropertyGrid, ObjectInspector (Infragistics, Telerik, DevExpress) | Built (`src/ui/organisms/data/property_grid.ferro`) |
| **Query / Filter Expression Builder** | Organism | QueryBuilder, DataFilter, FilterControl (Syncfusion, Telerik, DevExpress, Infragistics) | Built (`src/ui/organisms/data/filter_expression_builder.ferro`) |
| **Faceted Filter Bar** | Organism | IndexFilters, Saved Views + Facet Pills (Polaris, AG Grid, Linear) | Built (Forms, Overlays & Navigation — `src/ui/organisms/data/faceted_filter_bar.ferro`) |
| **Data View / Resource List** | Organism | ListView, DataView, ResourceList (Kendo, Prime, Polaris, Syncfusion) | Built (Selection, Data & Navigation — `src/ui/organisms/data/resource_list.ferro`) |
| **Virtual Scroller / Infinite List** | Organism | VirtualScroller, VirtualList (Vaadin, Prime, Infragistics, Syncfusion) | Built (`src/ui/organisms/data/virtual_scroll_list.ferro`) |
| **Pager / Paginator** | Molecule | Pager, Paginator, Pagination (All vendors) | Built (`src/ui/molecules/display/pager_control.ferro`) |
| **CRUD Composite** | Organism | Vaadin CRUD (Auto-wired Grid + Form + Filter + Delete) | Built (Selection, Data & Navigation — `src/ui/organisms/composites/record_crud_view.ferro`) |

## 6. Data Display, Identity & Status (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Typography Primitives** | Atom | Heading, Text, Label, Code, Kbd, StatCounter, MiddleTruncatePath (All vendors) | Built (`src/ui/atoms/typography/`) |
| **Icon & Brand Marks** | Atom | Icon, SVGIcon, BrandMark (All vendors) | Built (`src/ui/atoms/identity/`) |
| **Avatar & Avatar Group** | Atom / Mol | Avatar, AvatarGroup (All vendors) | Built (`src/ui/atoms/identity/avatar.ferro`, `src/ui/molecules/display/avatar_group.ferro`) |
| **Execution Access Badge** | Molecule | Autonomy/Access Level Indicator + Settings trigger (`v0.5.1`) | Built (`src/ui/molecules/display/execution_access_badge.ferro`) |
| **Persona / Entity Badge** | Molecule | Persona, UserSummary (Fluent 2, Spectrum) | Built (Media, Overlays & Utilities — `src/ui/molecules/display/persona_badge.ferro`) |
| **Badge & Status Light** | Atom | Badge, StatusLight, DotIndicator (All vendors, Spectrum) | Built (`src/ui/atoms/indicators/badge.ferro`, `status_light.ferro`) |
| **Chip / Tag** | Atom | Chip, Tag, Pill (All vendors) | Built (`src/ui/atoms/indicators/chip.ferro`, `kind_chip.ferro`) |
| **Card & Metric / KPI Card** | Molecule | Card, Statistic, MetricCard (All vendors) | Built (`src/ui/molecules/display/ui_card.ferro`, `metric_card.ferro`, `metric_trend_card.ferro`) |
| **Descriptions / Key-Value List** | Molecule | Descriptions, DescriptionList (Ant, Polaris) | Built (Forms, Overlays & Navigation — `src/ui/molecules/display/descriptions_list.ferro`) |
| **Tree View** | Organism | TreeView, RichTreeView (All vendors, MUI X) | Built (`src/ui/organisms/data/tree_view.ferro`) |
| **JSON / Object Tree Inspector** | Organism | JsonViewer, ObjectTree (DevTools, operations consoles) | Built (`src/ui/organisms/data/json_tree_inspector.ferro`) |
| **Timeline / Activity Feed** | Organism | Timeline, ActivityStream (Telerik, Ant, Prime, Syncfusion) | Built (`src/ui/organisms/data/timeline_feed.ferro`) |
| **Comparison / Status Matrix** | Organism | FeatureMatrix, MatrixGrid (Operations consoles) | Built (`src/ui/organisms/data/comparison_matrix.ferro`, `status_matrix.ferro`) |
| **Log & Audit Stream Viewer** | Organism | LogViewer, AuditTable (Observability consoles) | Built (`src/ui/organisms/data/log_viewer.ferro`, `audit_log_table.ferro`) |
| **Empty State** | Molecule | Empty, EmptyState (Ant, Polaris, Spectrum) | Built (`src/ui/molecules/display/empty_state.ferro`) |
| **Result / Error Status Page** | Organism | Result (403/404/500/Success summary page — Ant, Polaris) | Built (Media, Overlays & Utilities — `src/ui/organisms/composites/result_status_page.ferro`) |
| **Barcode & QR Code** | Atom | Barcode, QRCode (Telerik, DevExpress, Syncfusion, Infragistics, Ant) | Built (Media, Overlays & Utilities — `src/ui/atoms/indicators/barcode_qr_code.ferro`) |
| **Watermark Layer** | Atom | Watermark (Ant, DevExpress, Telerik) | Built (Media, Overlays & Utilities — `src/ui/atoms/layout/watermark_layer.ferro`) |
| **Marquee / Live Ticker** | Molecule | Ticker, Marquee (Financial / ops dashboards) | Built (Media, Overlays & Utilities — `src/ui/molecules/display/marquee_ticker.ferro`) |

## 7. Navigation & Command Surfaces (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **App Bar / Site Header & Footer** | Organism | AppBar, UI Shell Header, Footer (All vendors) | Built (`src/ui/organisms/navigation/app_bar_header.ferro`, `site_header.ferro`, `site_footer.ferro`) |
| **Sidebar / Navigation Rail** | Organism | Sidebar, NavigationDrawer, SideNav (All vendors) | Built (`src/ui/organisms/navigation/sidebar_nav.ferro`) |
| **Menu Bar (Horizontal Nested)** | Organism | MenuBar, MainMenu (Telerik, Syncfusion, Prime, DevExpress) | Built (Forms, Overlays & Navigation — `src/ui/organisms/navigation/menu_bar.ferro`) |
| **Mega Menu** | Organism | MegaMenu (Prime, Kendo, Syncfusion) | Built (Selection, Data & Navigation — `src/ui/organisms/navigation/mega_menu.ferro`) |
| **Conversation Scope Bar** | Molecule | Project vs Global scope + Thread switcher (`v0.5.1`) | Built (`src/ui/molecules/navigation/conversation_scope_bar.ferro`) |
| **Dropdown Menu** | Molecule | Menu, TieredMenu, DropdownMenu (All vendors) | Built (`src/ui/molecules/navigation/dropdown_menu.ferro`) |
| **Context Menu** | Molecule | ContextMenu (All vendors) | Built (`src/ui/molecules/overlays/context_menu_surface.ferro`) |
| **Ribbon Bar** | Organism | Ribbon, RadRibbonView, DxRibbon (Infragistics, Telerik, DevExpress, Syncfusion) | Built (`src/ui/organisms/navigation/ribbon_bar.ferro`) |
| **Panel Bar / Outlook Bar** | Organism | PanelBar, OutlookBar, NavBar (Telerik, Infragistics, DevExpress) | Built (`src/ui/organisms/navigation/panel_bar_nav.ferro`) |
| **Tab Strip & Dock Tabs** | Molecule | Tabs, TabStrip, TabView, TabPanel (All vendors) | Built (`src/ui/molecules/navigation/tab_strip.ferro`, `nested_tab_bar.ferro`, `src/ui/organisms/navigation/dock_tab_group.ferro`) |
| **Accordion / Collapse** | Molecule | Accordion, ExpansionPanel, Collapse (All vendors) | Built (`src/ui/molecules/navigation/accordion.ferro`, `accordion_group.ferro`) |
| **Breadcrumbs** | Molecule | Breadcrumb (All vendors) | Built (`src/ui/molecules/navigation/breadcrumbs.ferro`) |
| **Stepper / Wizard** | Mol / Org | Stepper, Steps, Wizard (All vendors) | Built (`src/ui/molecules/navigation/stepper.ferro`, `src/ui/organisms/workspace/wizard_shell.ferro`) |
| **Bottom Navigation Bar** | Organism | BottomNavigation, TabBar (Infragistics, Kendo, MUI) | Built (`src/ui/organisms/navigation/bottom_nav_bar.ferro`) |
| **Command Palette** | Organism | CommandPalette, Spotlight (`Cmd+K`) | Built (`src/ui/organisms/navigation/command_palette.ferro`) |
| **Scroll Spy / In-Page Anchor** | Organism | Anchor, TableOfContents (Ant, Bootstrap) | Built (`src/ui/organisms/workspace/scroll_spy_layout.ferro`) |
| **Back-to-Top / ScrollTop** | Atom | ScrollTop, BackTop (Prime, Ant) | Built (Media, Overlays & Utilities — `src/ui/atoms/actions/back_to_top.ferro`) |
| **Shortcut Cheat Sheet** | Molecule | ShortcutOverlay (Linear, GitHub, VS Code) | Built (`src/ui/molecules/overlays/shortcut_overlay.ferro`) |

## 8. Layout, Windowing & Workspace Architecture (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Layout Primitives** | Atom | Flex, Stack, Cluster, Grid, Divider, Spacer, Surface, ScrollArea, AspectFrame | Built (`src/ui/atoms/layout/`) |
| **Splitter Handle** | Atom | Resize sash with ARIA separator, keyboard step & persistence (`v0.5.1`) | Built (`src/ui/atoms/layout/splitter_handle.ferro`) |
| **Responsive / Bento / Masonry Grid** | Molecule | ResponsiveBox, GridLayout, Masonry (DevExtreme, MUI, Ant) | Built (`src/ui/molecules/layout/responsive_grid.ferro`, `bento_grid.ferro`, `masonry_grid.ferro`) |
| **Dashboard / Tile Layout Manager** | Molecule | TileLayout, DashboardLayout, TileManager (Telerik, Syncfusion, Infragistics) | Built (`src/ui/molecules/layout/tile_layout_grid.ferro`) |
| **Splitter / Resizable Split Pane** | Organism | Splitter, SplitContainer (All vendors) | Built (`src/ui/organisms/workspace/resizable_split_pane.ferro`, `splitter_stack3.ferro`) |
| **IDE Dock Manager** | Organism | DockManager, RadDocking, DockLayoutManager (Infragistics, Telerik, DevExpress) | Built (`src/ui/organisms/workspace/dock_split_tree.ferro`, `dockable_panel_container.ferro`) |
| **MDI & Floating Window Manager** | Organism | Window, DocumentManager, MDI (Telerik, DevExpress, Infragistics) | Built (`src/ui/organisms/workspace/mdi_workspace.ferro`, `src/ui/organisms/overlays/draggable_window_host.ferro`) |
| **Carousel / ScrollView Deck** | Organism | Carousel, ScrollView (Infragistics, Telerik, Syncfusion, Ant, Prime) | Built (`src/ui/organisms/navigation/scroll_view_carousel.ferro`) |
| **Fieldset / Well / Collapsible Panel** | Molecule | Fieldset, Well, Panel (Prime, Spectrum, DevExpress) | Built (`src/ui/molecules/layout/collapsible_frame.ferro`, `panel_frame.ferro`) |
| **Affix / Sticky Container** | Molecule | Affix, StickyContainer (Ant, Polaris) | Built (`src/ui/molecules/layout/sticky_stack_frame.ferro`) |
| **App Shell & Page Templates** | Template | AppLayout, UI Shell, MasterDetail, Workbench (Vaadin, Carbon, Fluent) | Built (`src/ui/templates/`) |

## 9. Overlays, Modals & Onboarding (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Modal Dialog** | Organism | Dialog, Modal, Popup (All vendors) | Built (`src/ui/organisms/overlays/modal_dialog.ferro`) |
| **Inline Confirm** | Molecule | InlineConfirm (Telerik, Polaris) | Built (`src/ui/molecules/forms/inline_confirm.ferro`) |
| **Popconfirm** | Molecule | ConfirmDialog, Popconfirm (Prime, Ant, Telerik) | Built (Forms, Overlays & Navigation — `src/ui/molecules/overlays/popconfirm.ferro`) |
| **Drawer / Slide-Over Sheet** | Organism | Drawer, Offcanvas, Sheet (All vendors) | Built (`src/ui/organisms/overlays/drawer.ferro`, `slide_over_drawer.ferro`, `sheet_modal.ferro`) |
| **Tearsheet** | Organism | Tearsheet (IBM Carbon) | Built (Media, Overlays & Utilities — `src/ui/organisms/overlays/tearsheet.ferro`) |
| **Action Sheet** | Organism | ActionSheet, BottomSheet (DevExtreme, Syncfusion) | Built (Media, Overlays & Utilities — `src/ui/organisms/overlays/action_sheet.ferro`) |
| **Popover / Tooltip** | Molecule | Popover, OverlayPanel, Flyout, Tooltip (All vendors) | Built (`src/ui/molecules/overlays/popover_tooltip_host.ferro`) |
| **Hover / Preview Card** | Molecule | HoverCard (Radix, GitHub, Linear) | Built (Media, Overlays & Utilities — `src/ui/molecules/overlays/hover_preview_card.ferro`) |
| **Guided Tour / Coachmark** | Organism | Tour, TeachingBubble, Coachmark (Ant, Fluent 2, Ignite UI) | Built (Media, Overlays & Utilities — `src/ui/organisms/overlays/guided_tour.ferro`) |

## 10. Feedback, Progress & Notifications (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Alert / Inline Callout** | Molecule | Alert, Message, Callout (All vendors) | Built (`src/ui/molecules/display/alert_callout.ferro`) |
| **Status Banner** | Molecule | Banner, AnnouncementBar (Infragistics, Polaris) | Built (`src/ui/molecules/display/status_banner.ferro`) |
| **Toast / Snackbar Queue** | Molecule | Toast, Snackbar, Notification (All vendors) | Built (`src/ui/molecules/overlays/notification_stack.ferro`) |
| **Notification Center / Inbox** | Organism | NotificationCenter, ActivityTray (App shells) | Built (`src/ui/organisms/overlays/notification_center.ferro`) |
| **Linear & Chunked Progress Bar** | Atom | ProgressBar, ChunkProgressBar (Telerik, All vendors) | Built (`src/ui/atoms/indicators/progress.ferro`, `chunk_progress_bar.ferro`) |
| **Circular Progress & Spinner** | Atom | ProgressRing, CircularProgress, LoadIndicator (All vendors) | Built (`src/ui/atoms/indicators/progress_ring.ferro`, `spinner.ferro`) |
| **Skeleton Loader** | Atom | Skeleton, SkeletonPage (Telerik, Syncfusion, Polaris, Ant) | Built (`src/ui/atoms/indicators/skeleton.ferro`) |
| **Blocking Load Panel / Busy Veil** | Molecule | LoadPanel, BusyIndicator, BlockUI (DevExtreme, Telerik, Prime) | Built (Forms, Overlays & Navigation — `src/ui/molecules/overlays/blocking_load_panel.ferro`) |

## 11. Documents, Rich Editing & Code (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Rich Text Editor (WYSIWYG)** | Organism | Editor, HtmlEditor, RichTextEditor (Telerik, DevExpress, Syncfusion, Prime) | Built (`src/ui/organisms/editors/rich_text_editor.ferro`) |
| **Block Document Editor** | Organism | BlockEditor (Syncfusion, TipTap) | Built (Authoring, Scheduling & AI — `src/ui/organisms/editors/block_editor.ferro`) |
| **Paginated Word Processor** | Organism | DocumentEditor, RichEditControl (Syncfusion, DevExpress, Telerik) | Built (Authoring, Scheduling & AI — `src/ui/organisms/editors/document_processor.ferro`) |
| **Markdown Split Editor** | Organism | MarkdownEditor | Built (Authoring, Scheduling & AI — `src/ui/organisms/editors/markdown_editor.ferro`; viewer: `markdown_view.ferro`) |
| **Code / Syntax Editor** | Organism | SyntaxEditor, CodeEditor (Infragistics, Monaco, CodeMirror) | Built (Authoring, Scheduling & AI — `src/ui/organisms/editors/code_editor.ferro`; viewer: `code_view.ferro`) |
| **Diff Viewer** | Organism | DiffViewer, SplitDiff (GitHub, VS Code, JetBrains) | Built (`src/ui/organisms/editors/diff_viewer.ferro`, `file_tree_diff.ferro`) |
| **PDF Viewer & Annotator** | Organism | PdfViewer, RadPdfViewer (Telerik, DevExpress, Syncfusion) | Built (`src/ui/organisms/editors/pdf_document_viewer.ferro`) |
| **File Manager / Explorer** | Organism | FileManager, FileExplorer (Syncfusion, DevExpress, Telerik) | Built (`src/ui/organisms/editors/file_manager_explorer.ferro`) |
| **Report Viewer** | Organism | DocumentViewer, ReportViewer (Telerik Reporting, DevExpress) | Built (Authoring, Scheduling & AI — `src/ui/organisms/editors/report_viewer.ferro`) |
| **Interactive Terminal Surface** | Organism | Terminal, ConsoleView (Prime Terminal, VS Code) | Built (Authoring, Scheduling & AI — `src/ui/organisms/workspace/interactive_terminal.ferro`; dock: `console_dock.ferro`) |

## 12. Diagrams, Boards & Visual Workflows (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Diagram / Flowchart Canvas** | Organism | Diagram, RadDiagram, dxDiagram, NodeGraph (Telerik, DevExpress, Syncfusion, Infragistics) | Built (`src/ui/organisms/diagrams/diagram_flow_canvas.ferro`) |
| **Organization Chart** | Organism | OrgChart, OrganizationChart (Prime, Syncfusion, Telerik) | Built (`src/ui/organisms/diagrams/org_chart_view.ferro`) |
| **Mind Map Canvas** | Organism | MindMap (Syncfusion, Telerik) | Built (Authoring, Scheduling & AI — `src/ui/organisms/diagrams/mind_map_canvas.ferro`) |
| **Kanban / Task Board** | Organism | Kanban, TaskBoard (Syncfusion, Bryntum, Telerik) | Built (`src/ui/organisms/diagrams/kanban_board.ferro`, `task_board_view.ferro`) |
| **Infinite Whiteboard Canvas** | Organism | Whiteboard, Freehand Canvas | Built (Authoring, Scheduling & AI — `src/ui/organisms/diagrams/whiteboard_canvas.ferro`) |

## 13. Media, Imaging & Creative Tools (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Image Viewer & Lightbox** | Molecule | Image Preview, Lightbox (Ant, Prime, Telerik) | Built (Media, Overlays & Utilities — `src/ui/molecules/display/image_lightbox.ferro`) |
| **Media Gallery / Filmstrip** | Organism | Galleria, PhotoGallery (Prime, DevExpress) | Built (Media, Overlays & Utilities — `src/ui/organisms/editors/media_gallery.ferro`) |
| **Image Editor** | Organism | ImageEditor (Syncfusion, Telerik) | Built (`src/ui/organisms/editors/image_editor_stage.ferro`) |
| **Before / After Image Compare** | Molecule | ImageCompare, CurtainSlider (Prime) | Built (Media, Overlays & Utilities — `src/ui/molecules/display/image_compare_slider.ferro`) |
| **Audio & Video Media Player** | Organism | MediaPlayer (Telerik, Syncfusion) | Built (`src/ui/organisms/editors/media_player_control.ferro`) |
| **Audio Waveform / Timeline Scrubber** | Molecule | WaveformScrubber, TimecodeRuler | Built (Media, Overlays & Utilities — `src/ui/molecules/navigation/waveform_scrubber.ferro`; companion: `checkpoint_scrubber.ferro`) |

## 14. AI, Conversational & Generative UI (`ferro-ui`)

| Component | Type | Vendor Aliases / Sources | Status |
| :--- | :--- | :--- | :--- |
| **Conversational Chat Thread** | Organism | Chat, ConversationalUI, dxChat (All vendors) | Built (`src/ui/organisms/genui/chat_thread.ferro`) |
| **Prompt Composer** | Molecule | ChatInput, PromptBox | Built (`src/ui/molecules/forms/prompt_composer.ferro`) |
| **AI Assist / Prompt Studio** | Organism | AIPrompt, AIAssistView (Kendo, Syncfusion) | Built (`src/ui/organisms/genui/ai_assist_prompt_view.ferro`) |
| **Assistant Dock** | Organism | Dockable AI Assistant shell (`v0.5.1`) | Built (`src/ui/organisms/genui/assistant_dock.ferro`) |
| **Inline AI Assist / Smart Paste** | Molecule | InlineAIAssist, SmartPaste (Syncfusion, Telerik, DevExpress) | Built (Authoring, Scheduling & AI — `src/ui/molecules/forms/inline_ai_assist.ferro`) |
| **Agent Trace / Tool Call Card** | Mol / Org | ReasoningTrace, ToolCallCard | Built (`src/ui/molecules/display/tool_call_card.ferro`, `src/ui/organisms/genui/agent_stage.ferro`) |
| **Human-in-the-Loop Approval Gate** | Molecule | ApprovalCard, ActionReview | Built (`src/ui/molecules/display/approval_gate.ferro`) |
| **Generative UI Protocol Surface** | Organism | A2UI / OpenUI Surface | Built (`src/ui/genui/`) |
| **Citation & Source Inspector** | Molecule | InlineCitation, GroundingDrawer | Built (Authoring, Scheduling & AI — `src/ui/molecules/display/citation_inspector.ferro`) |

## 15. Data Visualization, Gauges & Geospatial *(Peer Repo: `Helms-AI/ferro-charts` — Layer 1B)*

> Per the Ferro 5-layer DAG, these belong in peer library `Helms-AI/ferro-charts` and compose into `ferro-ui` via `UiNode.Custom` + `ExtensionRegistry`.

| Component | Type | Vendor Sources |
| :--- | :--- | :--- |
| **Cartesian Charts** *(Line, Spline, Step, Area, Bar, Column, Stacked, Combo)* | Organism | Infragistics, Telerik, DevExpress, Syncfusion, MUI X |
| **Part-to-Whole Charts** *(Pie, Donut, Sunburst, Funnel, Pyramid)* | Organism | Infragistics, Telerik, DevExpress, Syncfusion |
| **Statistical & Scientific Charts** *(Scatter, Bubble, BoxPlot, Histogram, Waterfall, ErrorBar, Smith)* | Organism | Infragistics, DevExpress, Syncfusion, Telerik |
| **Financial / Stock Charts** *(OHLC, Candlestick, Technical Indicators, Volume Pane)* | Organism | Infragistics FinancialChart, Telerik StockChart, DevExpress, Syncfusion |
| **Polar & Radar Charts** *(Radar/Spider, Polar Area, Wind Rose)* | Organism | Infragistics, Telerik, DevExpress, Syncfusion |
| **Hierarchical & Flow Visualizations** *(Treemap, Sankey, Chord, Flamegraph)* | Organism | DevExpress, Syncfusion, Telerik, Infragistics |
| **Matrix & Density Charts** *(Heatmap, Calendar Heatmap, Contour)* | Organism | Syncfusion, Telerik, DevExpress |
| **Sparkline** *(Inline Line/Bar/Area/Win-Loss)* | Atom / Mol | Infragistics, Telerik, DevExpress, Syncfusion, MUI X |
| **Linear, Radial & Arc Gauges** | Organism | Infragistics, Telerik, DevExpress, Syncfusion |
| **Bullet Graph / Chart** | Molecule | Infragistics, Telerik, DevExpress, Syncfusion |
| **Range Navigator / Chart Brush** | Molecule | DevExtreme RangeSelector, Syncfusion RangeNavigator |
| **Geographic & Vector Map** *(Tile + Choropleth + Markers + Routes)* | Organism | Infragistics, Telerik, DevExpress, Syncfusion |

## 16. Visual Designers & Authoring Studios *(Downstream Repo: `Helms-AI/ferro-designer` — Layer 2)*

| Component | Type | Vendor Sources |
| :--- | :--- | :--- |
| **Visual Dashboard Designer** | Organism | DevExpress DashboardDesigner, Telerik |
| **End-User Report Designer** | Organism | DevExpress ReportDesigner, Telerik Reporting |
| **Visual Form / Schema Builder** | Organism | Low-Code Form Designers |
| **Cross-App Theme Studio** | Page | Local preview exists in `src/ui/organisms/composites/theme_token_workshop.ferro`; full studio lives in `ferro-designer` |

---

## Domain Build Groups

- **Forms, Overlays & Navigation (Built — 10 components):** `DropdownButton`, `PasswordInput`, `CheckboxGroup`, `InPlaceEditable`, `ValidationSummary`, `DescriptionsList`, `Popconfirm`, `BlockingLoadPanel`, `FacetedFilterBar`, `MenuBar`.
- **Selection, Data & Navigation (Built — 14 components):** `ButtonGroup`, `CopyButton`, `CurrencyUnitInput`, `MentionInput`, `Cascader`, `ReorderableListBox`, `EntityPicker`, `SchemaDataForm`, `RepeatableFieldArray`, `StandaloneCalendar`, `HierarchicalGrid`, `ResourceList`, `RecordCrudView`, `MegaMenu`.
- **Authoring, Scheduling & AI (Built — 12 components):** `RecurrenceRuleEditor`, `InlineAiAssist`, `CitationInspector`, `BlockEditor`, `DocumentProcessor`, `CodeEditor`, `MarkdownEditor`, `ReportViewer`, `ResourceTimelineScheduler`, `MindMapCanvas`, `WhiteboardCanvas`, `InteractiveTerminal`.
- **Media, Overlays & Utilities (Built — 16 components):** `BackToTop`, `BarcodeQrCode`, `WatermarkLayer`, `ColorWheelArea`, `PhoneInput`, `ImageLightbox`, `ImageCompareSlider`, `PersonaBadge`, `MarqueeTicker`, `HoverPreviewCard`, `WaveformScrubber`, `GuidedTour`, `Tearsheet`, `ActionSheet`, `MediaGallery`, `ResultStatusPage`.

## Overlap & Consolidation Notes

Existing overlapping pairs worth consolidating in a dedicated refactor pass:

- `src/ui/atoms/inputs/input.ferro` vs. `src/ui/atoms/inputs/text_field.ferro`
- `src/ui/organisms/diagrams/kanban_board.ferro` vs. `src/ui/organisms/diagrams/task_board_view.ferro`
- `src/ui/molecules/layout/tile_grid.ferro` vs. `src/ui/molecules/layout/tile_layout_grid.ferro`
- Specialized `src/ui/organisms/workspace/split_*_frame.ferro` organisms that can be parameterized into a smaller core set.
