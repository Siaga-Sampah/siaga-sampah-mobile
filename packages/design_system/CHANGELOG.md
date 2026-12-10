## Unreleased

### Changed
- Updated `StepProgressIndicator` widget test to the 3-step pickup flow
  (`Diajukan` → `Terjadwal` → `Selesai`); the `Ditinjau` step was removed with
  the `reviewed` pickup status.

## 0.0.1

### Added
- Forest Teal design tokens: colors, 4-pt spacing, radii, component sizes, and
  motion durations.
- `AppTypography` scale derived from the Figma exports.
- `AppTheme.light` Material 3 theme with button, input, navigation, bottom
  sheet, divider, and snackbar styling.
- Reusable components:
  - `AppButton` (primary, secondary, ghost, danger, loading, optional icon).
  - `AppCard`, `SectionHeader`, `AppInfoRow`, `AppAvatar`.
  - `StatusPill` with semantic tones and explicit text labels.
  - `RoleBadge`, `AppHeader` with notification badge.
  - `KpiSummaryBanner` and `KpiMetric`.
  - `FilterChipBar`, `StepProgressIndicator`, `AppBottomNavigationBar`.
  - `AppTextField`, `AppSearchField`.
  - `AppBottomSheet` and a `show` helper.
  - `AppLoadingView`, `AppEmptyView`, `AppErrorView`.
- Widget tests for tokens, theme, components, inputs, navigation, overlays, and
  feedback states.
- Depends on `core` for shared string helpers.
