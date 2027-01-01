# List of controls

All 312 controls in the catalogue, with the style functions that each one uses.

The list comes from drawing each control with version 0.7.2. “Shared” means that the basic styles and `emit_deterministic_atom_css` are enough. [How to use a control](controls)

## AI assistant

| Control | Style functions |
|---|---|
| `AgentStage` | `emit_ds_layout_css` |
| `AiAssistPromptView` | `emit_enterprise_overlays_feedback_css`, `emit_layout_shells_css` |

## Buttons

| Control | Style functions |
|---|---|
| `BackToTop` | `emit_media_overlays_utilities_css` |
| `DropdownButton` | `emit_forms_overlays_nav_css` |
| `EdgeTabHandle` | Shared |
| `IconButton` | Shared |
| `LinkButton` | Shared |
| `SplitButton` | `emit_enterprise_editors_css` |
| `ToggleButton` | Shared |

## Data

| Control | Style functions |
|---|---|
| `ActivityMatrix` | `emit_enterprise_workflow_css`, `emit_data_mgmt_css` |
| `AuditLogTable` | `emit_enterprise_workflow_css`, `emit_data_mgmt_css` |
| `CalendarScheduler` | `emit_enterprise_pro_css` |
| `ComparisonMatrix` | `emit_overlays_pro_css` |
| `DataGrid` | `emit_data_mgmt_css` |
| `DualListTransfer` | `emit_enterprise_editors_css`, `emit_data_mgmt_css` |
| `FacetedFilterBar` | `emit_forms_overlays_nav_css` |
| `FilterExpressionBuilder` | `emit_enterprise_grid_suite_css`, `emit_layout_shells_css` |
| `GanttChartPanel` | `emit_enterprise_grid_suite_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `HierarchicalGrid` | `emit_selection_data_nav_css` |
| `JsonTreeInspector` | `emit_enterprise_editors_css` |
| `LogViewer` | `emit_enterprise_editors_css`, `emit_data_mgmt_css` |
| `PivotTable` | `emit_enterprise_editors_css`, `emit_data_mgmt_css` |
| `PropertyGrid` | `emit_data_mgmt_css` |
| `ResourceList` | `emit_selection_data_nav_css` |
| `ResourceTimelineScheduler` | `emit_authoring_scheduling_ai_css` |
| `SchemaDataForm` | `emit_selection_data_nav_css` |
| `SpreadsheetGrid` | `emit_enterprise_grid_suite_css`, `emit_data_mgmt_css` |
| `StatusMatrix` | `emit_dev_productivity_css` |
| `TimelineFeed` | `emit_enterprise_pro_css` |
| `TreeList` | `emit_enterprise_pro_css`, `emit_data_mgmt_css` |
| `TreeView` | `emit_data_mgmt_css` |
| `VirtualScrollList` | `emit_dev_productivity_css`, `emit_data_mgmt_css` |

## Diagrams

| Control | Style functions |
|---|---|
| `DiagramFlowCanvas` | `emit_enterprise_diagrams_boards_css`, `emit_layout_shells_css` |
| `KanbanBoard` | `emit_workspace_pro_css` |
| `MindMapCanvas` | `emit_authoring_scheduling_ai_css` |
| `OrgChartView` | `emit_enterprise_diagrams_boards_css` |
| `TaskBoardView` | `emit_enterprise_diagrams_boards_css`, `emit_layout_shells_css` |
| `WhiteboardCanvas` | `emit_authoring_scheduling_ai_css` |

## Display

| Control | Style functions |
|---|---|
| `AlertCallout` | `emit_overlays_pro_css` |
| `ApprovalGate` | `emit_genui_studio_css` |
| `AvatarGroup` | `emit_nav_overlays_css` |
| `CitationInspector` | `emit_authoring_scheduling_ai_css` |
| `CommandBlockGutter` | `emit_overlays_pro_css` |
| `ContextPressureRibbon` | Shared |
| `CopyButton` | `emit_selection_data_nav_css` |
| `DescriptionsList` | `emit_forms_overlays_nav_css` |
| `EmptyState` | `emit_nav_overlays_css` |
| `EnvelopeCard` | `emit_ds_layout_css`, `emit_ds_atoms_css` |
| `ExecutionAccessBadge` | `emit_dock_assistant_css` |
| `ImageCompareSlider` | `emit_media_overlays_utilities_css` |
| `ImageLightbox` | `emit_media_overlays_utilities_css` |
| `InstallCommand` | `emit_ds_identity_css` |
| `MarqueeTicker` | `emit_media_overlays_utilities_css` |
| `MetricTrendCard` | `emit_workspace_pro_css`, `emit_data_mgmt_css` |
| `PagerControl` | `emit_enterprise_grid_suite_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `PersonaBadge` | `emit_media_overlays_utilities_css` |
| `ProjectCard` | `emit_ds_identity_css`, `emit_ds_atoms_css` |
| `QuotaBurnGauge` | Shared |
| `SelectionActionBar` | `emit_enterprise_editors_css`, `emit_data_mgmt_css` |
| `StatDeck` | `emit_workspace_framing_css` |
| `ToolCallCard` | `emit_genui_studio_css` |
| `UiCard` | `emit_nav_overlays_css` |

## Editors

| Control | Style functions |
|---|---|
| `BlockEditor` | `emit_authoring_scheduling_ai_css` |
| `CodeEditor` | `emit_authoring_scheduling_ai_css` |
| `CodeView` | `emit_inputs_editors_css` |
| `DiffViewer` | `emit_genui_studio_css` |
| `DocumentProcessor` | `emit_authoring_scheduling_ai_css` |
| `FileManagerExplorer` | `emit_enterprise_documents_media_css`, `emit_layout_shells_css` |
| `FileTreeDiff` | `emit_genui_studio_css`, `emit_dev_productivity_css` |
| `ImageEditorStage` | `emit_enterprise_documents_media_css`, `emit_layout_shells_css` |
| `MarkdownEditor` | `emit_authoring_scheduling_ai_css` |
| `MarkdownView` | `emit_inputs_editors_css` |
| `MediaGallery` | `emit_media_overlays_utilities_css` |
| `MediaPlayerControl` | `emit_enterprise_documents_media_css`, `emit_layout_shells_css` |
| `PdfDocumentViewer` | `emit_enterprise_documents_media_css`, `emit_layout_shells_css` |
| `ReportViewer` | `emit_authoring_scheduling_ai_css` |
| `RichTextEditor` | `emit_dev_productivity_css`, `emit_data_mgmt_css` |
| `SignaturePad` | `emit_enterprise_documents_media_css`, `emit_layout_shells_css` |

## Forms

| Control | Style functions |
|---|---|
| `Cascader` | `emit_selection_data_nav_css` |
| `CheckboxGroup` | `emit_forms_overlays_nav_css` |
| `ChipInput` | `emit_inputs_editors_css` |
| `ColorGradientPicker` | `emit_enterprise_selectors_css`, `emit_layout_shells_css` |
| `ColorWheelArea` | `emit_media_overlays_utilities_css` |
| `ComboBox` | `emit_inputs_editors_css` |
| `CurrencyUnitInput` | `emit_selection_data_nav_css` |
| `DatePicker` | `emit_inputs_editors_css` |
| `DateRangePicker` | `emit_enterprise_inputs_pro_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DateTimePicker` | `emit_enterprise_inputs_pro_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DropDownTree` | `emit_enterprise_selectors_css`, `emit_data_mgmt_css` |
| `EntityPicker` | `emit_selection_data_nav_css` |
| `FileDropZone` | `emit_inputs_editors_css` |
| `InPlaceEditable` | `emit_forms_overlays_nav_css` |
| `InlineAiAssist` | `emit_authoring_scheduling_ai_css` |
| `InlineConfirm` | `emit_ds_identity_css`, `emit_adaptive_containers_css` |
| `MentionInput` | `emit_selection_data_nav_css` |
| `MultiColumnComboBox` | `emit_enterprise_selectors_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `OtpCodeInput` | `emit_enterprise_inputs_pro_css`, `emit_data_mgmt_css` |
| `PhoneInput` | `emit_media_overlays_utilities_css` |
| `PromptComposer` | `emit_genui_studio_css`, `emit_dock_assistant_css` |
| `RadioGroup` | `emit_inputs_editors_css` |
| `RecurrenceRuleEditor` | `emit_authoring_scheduling_ai_css` |
| `ReorderableListBox` | `emit_selection_data_nav_css` |
| `RepeatableFieldArray` | `emit_selection_data_nav_css` |
| `SegmentedControl` | `emit_ds_atoms_css` |
| `SpeechVoiceInputBar` | `emit_enterprise_overlays_feedback_css`, `emit_layout_shells_css` |
| `StandaloneCalendar` | `emit_selection_data_nav_css` |
| `SwitchToggleGroup` | `emit_enterprise_selectors_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `TagPicker` | `emit_enterprise_workflow_css`, `emit_data_mgmt_css` |
| `TimeDurationPicker` | `emit_enterprise_inputs_pro_css`, `emit_data_mgmt_css` |
| `TimePicker` | `emit_inputs_editors_css` |
| `ValidationSummary` | `emit_forms_overlays_nav_css`, `emit_pro_layouts_css` |

## Identity

| Control | Style functions |
|---|---|
| `Avatar` | `emit_nav_overlays_css` |
| `BrandMark` | `emit_ds_identity_css` |
| `FingerprintBadge` | `emit_ds_identity_css` |
| `ProductMark` | `emit_ds_identity_css` |

## Inputs

| Control | Style functions |
|---|---|
| `Checkbox` | `emit_inputs_editors_css` |
| `MaskedTextField` | `emit_enterprise_inputs_pro_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `NumericInput` | `emit_inputs_editors_css` |
| `PasswordInput` | `emit_forms_overlays_nav_css` |
| `RadioButton` | Shared |
| `RangeSlider` | `emit_enterprise_selectors_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `Rating` | `emit_enterprise_pro_css`, `emit_data_mgmt_css` |
| `Slider` | `emit_inputs_editors_css` |
| `TextArea` | `emit_inputs_editors_css` |
| `TextField` | `emit_inputs_editors_css` |

## Layout

| Control | Style functions |
|---|---|
| `AspectFrame` | `emit_page_framing_css` |
| `BentoGrid` | `emit_layouts_css` |
| `CardGroupColumnsFrame` | `emit_master_frames_css`, `emit_layout_shells_css` |
| `CenterContainer` | `emit_layouts_css` |
| `ClusterFlow` | `emit_layouts_css` |
| `CollapsibleFrame` | `emit_app_framing_css` |
| `FlexStack` | `emit_layouts_css` |
| `FormSection` | `emit_page_framing_css` |
| `MasonryGrid` | `emit_advanced_framing_css` |
| `PageHeader` | `emit_page_framing_css` |
| `PanelFrame` | `emit_app_framing_css` |
| `ResponsiveGrid` | `emit_layouts_css` |
| `ResponsiveGridMatrix` | `emit_layout_frames_pro_css`, `emit_layout_shells_css` |
| `RevealBlock` | `emit_ds_layout_css` |
| `RulerAxis` | Shared |
| `ScrollArea` | `emit_layouts_css` |
| `Spacer` | Shared |
| `SplitterHandle` | `emit_dock_assistant_css` |
| `StickyStackFrame` | `emit_layout_frames_pro_css`, `emit_layout_shells_css` |
| `Surface` | Shared |
| `TileGrid` | `emit_layout_shells_css` |
| `TileLayoutGrid` | `emit_enterprise_diagrams_boards_css`, `emit_data_mgmt_css`, `emit_layout_shells_css` |
| `ToggleColumnGridFrame` | `emit_pro_workspace_css`, `emit_layout_shells_css` |
| `WatermarkLayer` | `emit_media_overlays_utilities_css` |
| `WindowSurface` | `emit_app_framing_css`, `emit_data_mgmt_css` |

## Navigation

| Control | Style functions |
|---|---|
| `Accordion` | `emit_nav_overlays_css` |
| `AccordionGroup` | `emit_spatial_framing_css` |
| `ActionFooterBar` | `emit_spatial_framing_css`, `emit_data_mgmt_css` |
| `AppBarHeader` | `emit_enterprise_nav_chrome_css` |
| `BottomNavBar` | `emit_enterprise_nav_chrome_css` |
| `Breadcrumbs` | `emit_nav_overlays_css` |
| `ButtonGroup` | `emit_selection_data_nav_css` |
| `CheckpointScrubber` | Shared |
| `ChordLegendRail` | Shared |
| `CommandBar` | `emit_enterprise_workflow_css` |
| `CommandPalette` | `emit_nav_overlays_css` |
| `ConversationScopeBar` | `emit_dock_assistant_css` |
| `DockTabGroup` | `emit_app_framing_css` |
| `DropdownMenu` | `emit_enterprise_pro_css` |
| `LayoutPresetBar` | `emit_advanced_framing_css` |
| `MegaMenu` | `emit_selection_data_nav_css` |
| `MenuBar` | `emit_forms_overlays_nav_css` |
| `NestedTabBar` | Shared |
| `PanelBarNav` | `emit_enterprise_nav_chrome_css` |
| `PanelCarouselFrame` | `emit_layout_polish_css`, `emit_data_mgmt_css` |
| `RibbonBar` | `emit_enterprise_shells_css` |
| `ScrollViewCarousel` | `emit_enterprise_nav_chrome_css` |
| `SiteFooter` | `emit_ds_layout_css` |
| `SiteHeader` | `emit_ds_layout_css` |
| `SplitToolbar` | `emit_layout_shells_css` |
| `Stepper` | `emit_nav_overlays_css` |
| `StudioTitleBar` | Shared |
| `TabStrip` | `emit_nav_overlays_css` |
| `ToolbarBandFrame` | `emit_layout_polish_css`, `emit_layout_shells_css` |
| `WaveformScrubber` | `emit_media_overlays_utilities_css` |

## Overlays

| Control | Style functions |
|---|---|
| `ActionSheet` | `emit_media_overlays_utilities_css` |
| `BlockingLoadPanel` | `emit_forms_overlays_nav_css` |
| `ContextMenuSurface` | `emit_enterprise_nav_chrome_css` |
| `DockOverlayHost` | `emit_stage_framing_css` |
| `DraggableWindowHost` | `emit_enterprise_overlays_feedback_css`, `emit_layout_shells_css` |
| `FloatingActionMenu` | `emit_enterprise_nav_chrome_css` |
| `GuidedTour` | `emit_media_overlays_utilities_css` |
| `HoverPreviewCard` | `emit_media_overlays_utilities_css` |
| `NotificationCenter` | `emit_dev_productivity_css` |
| `NotificationStack` | `emit_nav_overlays_css` |
| `Popconfirm` | `emit_forms_overlays_nav_css`, `emit_data_mgmt_css` |
| `PopoverTooltipHost` | `emit_enterprise_overlays_feedback_css`, `emit_layout_shells_css` |
| `ResponsiveDrawerHost` | `emit_enterprise_shells_css` |
| `SheetModal` | `emit_workspace_framing_css`, `emit_adaptive_containers_css` |
| `ShortcutOverlay` | `emit_overlays_pro_css` |
| `SlideOverDrawer` | `emit_overlays_pro_css`, `emit_adaptive_containers_css` |
| `Tearsheet` | `emit_media_overlays_utilities_css` |

## Ready-made screens

| Control | Style functions |
|---|---|
| `CompositeFormWizard` | `emit_composites_css`, `emit_nav_overlays_css`, `emit_genui_studio_css`, `emit_data_mgmt_css`, `emit_inputs_editors_css` |
| `FilterableDataExplorer` | `emit_composites_css`, `emit_data_mgmt_css`, `emit_inputs_editors_css`, `emit_nav_overlays_css` |
| `RecordCrudView` | `emit_selection_data_nav_css` |
| `ResultStatusPage` | `emit_media_overlays_utilities_css`, `emit_pro_layouts_css` |
| `SplitCatalogInspector` | `emit_composites_css`, `emit_nav_overlays_css`, `emit_workspace_pro_css`, `emit_data_mgmt_css`, `emit_enterprise_editors_css`, `emit_genui_studio_css` |

## Status and progress

| Control | Style functions |
|---|---|
| `BarcodeQrCode` | `emit_media_overlays_utilities_css` |
| `Chip` | `emit_nav_overlays_css` |
| `ChunkProgressBar` | `emit_enterprise_overlays_feedback_css`, `emit_layout_shells_css` |
| `DotIndicator` | Shared |
| `HunkCell` | Shared |
| `KindChip` | `emit_ds_atoms_css` |
| `ProgressRing` | `emit_overlays_pro_css`, `emit_data_mgmt_css` |
| `ReserveTickBar` | Shared |
| `RouteMarker` | `emit_ds_atoms_css` |
| `SignalNode` | `emit_ds_atoms_css` |
| `Skeleton` | `emit_nav_overlays_css` |
| `Spinner` | `emit_nav_overlays_css` |
| `StateGlyph` | Shared |
| `StatusLight` | `emit_ds_atoms_css` |
| `TelemetryCell` | `emit_genui_studio_css` |
| `ZoneLockIndicator` | Shared |

## Text

| Control | Style functions |
|---|---|
| `ByteCell` | Shared |
| `CodeText` | Shared |
| `Heading` | Shared |
| `Kbd` | `emit_nav_overlays_css`, `emit_overlays_pro_css` |
| `Label` | Shared |
| `MiddleTruncatePath` | Shared |
| `MonoDiffStat` | Shared |
| `SectionLabel` | `emit_ds_atoms_css` |
| `StatCounter` | `emit_ds_atoms_css` |

## Workspaces

| Control | Style functions |
|---|---|
| `AdaptiveShell` | `emit_advanced_framing_css` |
| `BreakpointDeck` | `emit_enterprise_shells_css`, `emit_layout_shells_css` |
| `CanvasViewport` | `emit_spatial_framing_css`, `emit_data_mgmt_css` |
| `CollapsibleDeckFrame` | `emit_pro_layouts_css`, `emit_data_mgmt_css` |
| `CommandHeaderFrame` | `emit_pro_shells_css` |
| `CompareSplitFrame` | `emit_stage_framing_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `ConsoleDock` | `emit_page_framing_css` |
| `DockSplitTree` | `emit_workspace_framing_css` |
| `DockableInspectorSplit` | `emit_enterprise_frames_css`, `emit_layout_shells_css` |
| `DockablePanelContainer` | `emit_dock_assistant_css` |
| `DockedAuditLogFrame` | `emit_layout_milestone_81_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DockedCommandPaletteHost` | `emit_layout_milestone_90_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DockedDrawerPaletteFrame` | `emit_layout_milestone_72_css`, `emit_layout_shells_css` |
| `DockedFileExplorerFrame` | `emit_layout_milestone_87_css`, `emit_layout_shells_css` |
| `DockedFilterPopoverShell` | `emit_layout_milestone_96_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DualFooterSplitDialog` | `emit_workspace_shells_css`, `emit_data_mgmt_css` |
| `DualPaneComparisonMatrix` | `emit_layout_milestone_78_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `DualPanelLookupFrame` | `emit_app_shells_pro_css`, `emit_layout_shells_css` |
| `FocusStageFrame` | `emit_app_shells_pro_css` |
| `FooterDrawerFrame` | `emit_layout_milestone_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `HeaderBannerStageFrame` | `emit_master_frames_css` |
| `HeroSplitShell` | `emit_workspace_grids_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `InteractiveTerminal` | `emit_authoring_scheduling_ai_css` |
| `KanbanSwimlaneFrame` | `emit_layout_composer_css`, `emit_layout_shells_css` |
| `MasterDetailFrame` | `emit_page_framing_css` |
| `MdiWorkspace` | `emit_advanced_framing_css`, `emit_data_mgmt_css` |
| `MultiViewDeckFrame` | `emit_adaptive_containers_css`, `emit_layout_shells_css` |
| `PinnedActionFrame` | `emit_workspace_layouts_css`, `emit_data_mgmt_css` |
| `PinnedPreviewPane` | `emit_workspace_grids_css` |
| `PinnedSummaryRailFrame` | `emit_desktop_frames_css`, `emit_layout_shells_css` |
| `PropertyInspectorFrame` | `emit_stage_framing_css`, `emit_layout_shells_css` |
| `QuadrantGridFrame` | `emit_layout_milestone_css` |
| `ResizableCardDeck` | `emit_workspace_layouts_css`, `emit_layout_shells_css` |
| `ResizableMasterSplitFrame` | `emit_pro_containers_css`, `emit_layout_shells_css` |
| `ResizableSplitLogViewer` | `emit_layout_milestone_93_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `ResizableSplitPane` | `emit_workspace_pro_css`, `emit_dock_assistant_css` |
| `ResizableSplitPreviewFrame` | `emit_layout_milestone_75_css`, `emit_layout_shells_css` |
| `ResizableSplitTerminalFrame` | `emit_layout_milestone_84_css`, `emit_layout_shells_css` |
| `SafeAreaShellFrame` | `emit_layout_polish_css`, `emit_layout_shells_css` |
| `ScrollSpyLayout` | `emit_pro_shells_css` |
| `SplitActionBannerLayout` | `emit_pro_containers_css` |
| `SplitActionDrawerWizard` | `emit_layout_milestone_87_css`, `emit_layout_shells_css` |
| `SplitActionHeaderFrame` | `emit_layout_milestone_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitActionModalFrame` | `emit_pro_workspace_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitActionToolbarStage` | `emit_layout_milestone_93_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitAlertStackFrame` | `emit_layout_milestone_75_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitBreadcrumbShell` | `emit_layout_frames_pro_css`, `emit_data_mgmt_css` |
| `SplitCanvasInspectorGrid` | `emit_layout_milestone_81_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitChecklistWizardFrame` | `emit_desktop_frames_css`, `emit_data_mgmt_css` |
| `SplitCollapsibleNavFrame` | `emit_workspace_shells_css`, `emit_layout_shells_css` |
| `SplitCommandDrawerFrame` | `emit_layout_milestone_78_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitConsoleSplitFrame` | `emit_pro_containers_css`, `emit_layout_shells_css`, `emit_adaptive_containers_css` |
| `SplitDiffInspectorFrame` | `emit_desktop_frames_css`, `emit_layout_shells_css` |
| `SplitDiffTreeHost` | `emit_layout_milestone_96_css`, `emit_layout_shells_css` |
| `SplitDocumentHeaderFrame` | `emit_layout_milestone_84_css`, `emit_layout_shells_css` |
| `SplitDrawerFrame` | `emit_workspace_framing_css` |
| `SplitDrawerShelf` | `emit_layout_composer_css`, `emit_layout_shells_css` |
| `SplitFilterFeedFrame` | `emit_pro_workspace_css`, `emit_data_mgmt_css` |
| `SplitFilterMatrixFrame` | `emit_layout_milestone_81_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitFilterTreeFrame` | `emit_layout_milestone_72_css` |
| `SplitFormSectionNav` | `emit_layout_milestone_96_css` |
| `SplitGridToolbarHost` | `emit_layout_milestone_90_css`, `emit_layout_shells_css` |
| `SplitInspectorStepperFrame` | `emit_layout_milestone_78_css`, `emit_data_mgmt_css` |
| `SplitKanbanInspectorFrame` | `emit_layout_milestone_75_css`, `emit_layout_shells_css` |
| `SplitMetricAlertFrame` | `emit_layout_milestone_87_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `SplitMetricStripFrame` | `emit_adaptive_containers_css`, `emit_layout_shells_css` |
| `SplitNavigationShell` | `emit_workspace_layouts_css`, `emit_layout_shells_css` |
| `SplitOutlineCanvasFrame` | `emit_enterprise_frames_css`, `emit_layout_shells_css` |
| `SplitPreviewEditorFrame` | `emit_layout_composer_css`, `emit_layout_shells_css` |
| `SplitPropertySheetFrame` | `emit_layout_milestone_93_css`, `emit_layout_shells_css` |
| `SplitReleaseNotesFrame` | `emit_layout_milestone_90_css`, `emit_layout_shells_css` |
| `SplitRoleMatrixFrame` | `emit_layout_milestone_84_css`, `emit_layout_shells_css` |
| `SplitSidebarDrawerFrame` | `emit_master_frames_css`, `emit_layout_shells_css` |
| `SplitTimelineDetailFrame` | `emit_layout_milestone_72_css` |
| `SplitterStack3` | `emit_spatial_framing_css`, `emit_dock_assistant_css` |
| `StackedAccordionDrawerFrame` | `emit_workspace_shells_css` |
| `StepRailLayout` | `emit_workspace_grids_css` |
| `StickyRailLayout` | `emit_advanced_framing_css` |
| `StickyToolbarTableFrame` | `emit_enterprise_frames_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `TabWindowFrame` | `emit_pro_shells_css` |
| `TabbedInspectorFrame` | `emit_adaptive_containers_css` |
| `TimelineGridFrame` | `emit_pro_layouts_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `ViewportZoomStage` | `emit_pro_layouts_css`, `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `WizardShell` | `emit_layout_shells_css`, `emit_data_mgmt_css` |
| `WorkspaceSwitcherFrame` | `emit_app_shells_pro_css`, `emit_layout_shells_css` |
