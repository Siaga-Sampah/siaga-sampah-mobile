# design_system

Shared design tokens, theme, and reusable widgets for the four **Siaga Sampah
(SMPKL)** Flutter applications.

This package contains **no business logic, Riverpod providers, or repositories**.
Role-specific behaviour belongs in `apps/*`; generic UI belongs here.

## Contents

- **Tokens** (`AppColors`, `AppSpacing`, `AppRadii`, `AppSizes`,
  `AppDurations`) derived from `DESIGN.md`.
- **Typography** (`AppTypography`).
- **Theme** (`AppTheme.light`, Material 3, Forest Teal).
- **Components**:
  - Actions: `AppButton`.
  - Surfaces: `AppCard`, `AppBottomSheet`.
  - Data display: `KpiSummaryBanner`, `KpiMetric`, `SectionHeader`,
    `AppInfoRow`, `AppAvatar`, `StatusPill`, `RoleBadge`,
    `StepProgressIndicator`.
  - Inputs: `AppTextField`, `AppSearchField`, `FilterChipBar`.
  - Navigation: `AppHeader`, `AppBottomNavigationBar`, `AppBottomNavItem`.
  - States: `AppLoadingView`, `AppEmptyView`, `AppErrorView`.

## Usage

```dart
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppHeader(
                greeting: 'Selamat pagi, Budi',
                title: 'Dashboard',
                roleLabel: 'Warga',
              ),
              const SizedBox(height: AppSpacing.lg),
              const KpiSummaryBanner(
                metrics: [
                  KpiMetric(value: '3', label: 'Total pengajuan'),
                  KpiMetric(value: '2', label: 'Dalam proses'),
                  KpiMetric(value: '1', label: 'Selesai'),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Buat pengajuan baru',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
```

## Testing

```bash
cd packages/design_system
flutter test
```
