# DESIGN.md

> **Adaptation Note**: This document preserves the structural template of the baseline `DESIGN.md` and adapts theme tokens, colors, and component styling based on visual inspection of the four Figma exports in `docs/reference/` (`Role_Admin.png`, `Role_Collector.png`, `Role_Leader.png`, `Role_Resident.png`).  
> Values derived from visual inspection without raw Figma JSON/CSS inspector output are marked `[ESTIMATED]` with confidence level and evidence.

## 1. Design Principles

* Clean, minimal, and content-first
* Native mobile feel (prioritize iOS conventions, compatible with Android; status bar & home indicator follow iOS 9:41 reference frames in Figma)
* High readability and strong visual hierarchy
* Subtle depth, avoid heavy shadows (prefer `1px` borders and surface contrast)
* Consistent spacing and rhythm
* Light Mode is the primary theme across all four Figma role exports; dark surfaces are used exclusively for full-screen camera QR scanning overlays

## 2. Color System

### 2.1 Light Mode (Primary — Observed in All 4 Role PDFs)

* Primary (Brand Forest Teal): `#0D6E5B` `[ESTIMATED — High confidence; observed on primary CTA buttons ("Login", "Scan QRIS", "Simpan Data", "Kirim pengajuan", "Lanjutkan dengan BCA"), active bottom nav icons/tabs, and selected radio/filter chips across all 4 PDFs]`
* Primary Dark (KPI Banner & Dark Card Surface): `#094D40` `[ESTIMATED — High confidence; observed on Dashboard KPI summary banners, Iuran Rp25.000 card, and QR scanner dark background]`
* Primary Tint / Soft Surface: `#E6F4F1` `[ESTIMATED — High confidence; observed on active bottom nav pill/badge, QRIS preview containers, and selected filter chip backgrounds]`
* Background (Scaffold Canvas): `#F4F7F6` `[ESTIMATED — Medium-High confidence; cool off-white/mint-gray canvas behind white cards]`
* Surface (Cards & Sheets): `#FFFFFF` `[EXACT — observed on list cards, form inputs, bottom navigation bar, and modal bottom sheets]`
* Text Primary: `#111827` `[ESTIMATED — High confidence; dark charcoal headings, titles, and primary values]`
* Text Secondary: `#6B7280` `[ESTIMATED — High confidence; subtitles, timestamps, metadata, and inactive tab labels]`
* Border: `#E5E7EB` `[ESTIMATED — High confidence; 1px card borders, input borders, and subtle dividers]`
* Success (Text / Pill Bg): `#047857` / `#D1FAE5` `[ESTIMATED — High confidence; observed on "Aktif", "Lunas", "Selesai", "Terkonfirmasi", "Diterima" pills]`
* Warning (Text / Pill Bg): `#B45309` / `#FEF3C7` `[ESTIMATED — High confidence; observed on "Menunggu", "Proses", "Ditinjau", "Hampir lunas" pills and amber info callout boxes]`
* Error (Text / Pill Bg): `#DC2626` / `#FEE2E2` `[ESTIMATED — High confidence; observed on "Belum", "Ditolak", "Hapus", "6 KK belum", and destructive action icons]`
* Info / Scheduled (Text / Pill Bg): `#0369A1` / `#E0F2FE` `[ESTIMATED — Medium confidence; observed on "Terjadwal" status badge in Role_Resident.png]`

### 2.2 Dark Mode & Scanner Overlay

> **Figma Evidence Note**: None of the four role PDFs include a general Dark Mode theme. The baseline Dark Mode tokens below are **retained as structural placeholders (deferred)**, while the **QR Scanner Overlay** (`Scan QRIS Login`, `Scan QRIS · Mulai`) uses a dedicated dark surface in all role apps.

* Scanner Overlay Background: `#0B2E26` `[ESTIMATED — High confidence; dark forest-teal camera backdrop in Role_Leader.png, Role_Collector.png, Role_Resident.png]`
* Deferred Dark Mode Placeholders (not in MVP Figma):
  * Primary: `#34D399` `[INFERRED from baseline structure]`
  * Background: `#0B0F14`
  * Surface: `#111827`
  * Text Primary: `#F9FAFB`
  * Text Secondary: `#9CA3AF`
  * Border: `#1F2937`
  * Success: `#34D399`
  * Warning: `#FBBF24`
  * Error: `#F87171`

### 2.3 Rules

* Never use pure black (`#000000`) for body text or dark overlays
* Maintain minimum contrast ratio (WCAG AA) for readability, especially white text on `#0D6E5B` / `#094D40` banners
* Use Primary color for primary CTAs, active navigation states, and KPI header banners; keep list surfaces neutral white


## 3. Typography

* Font Family:
  * iOS: System (San Francisco) / `Inter` or `Plus Jakarta Sans` `[ESTIMATED — Figma renders a clean geometric sans-serif; exact font family name is not embedded in PDF text metadata]`
  * Android: Roboto (or matched geometric sans-serif via Google Fonts if approved)

### Scale

* Large Title (Screen Header e.g., `Dashboard`, `Analytic`): `24–28` / Bold `[ESTIMATED]`
* Title (Section / Sheet Header e.g., `Data tiap RT`, `Tambah Data RT`): `18–22` / SemiBold `[ESTIMATED]`
* Body (Card Title, Input Text, List Primary): `14–16` / Regular–Medium `[ESTIMATED]`
* Caption (Metadata, Subtitles, Timestamps): `12–13` / Regular `[ESTIMATED]`
* Small (Status Pills, Nav Labels, Role Badge): `10–11` / Medium–SemiBold `[ESTIMATED]`

### Rules

* Line height: `1.4 – 1.6`
* Avoid more than 3 font weights in one screen (Regular, Medium/SemiBold, Bold)
* Prioritize readability over style; use tabular numerals or bold weight for currency (`Rp25.000`, `Rp 3.250.000`) and KPI counts


## 4. Spacing System

Base unit: 4

* xs: 4
* sm: 8
* md: 12
* lg: 16
* xl: 24
* xxl: 32

### Rules

* Use consistent spacing scale only
* Avoid arbitrary values
* Prefer vertical rhythm (`12px–16px` between stacked list cards; `16px` internal card padding)


## 5. Layout & Safe Area

* Respect safe area (top notch & bottom gesture / home indicator)
* Default screen padding: `16`
* Content max width: full width (mobile-first)
* Avoid edge-to-edge text without padding
* Top Header Pattern: Greeting/context subtitle + bold Screen Title on the left, subtle role pill (`• Administrator`, `• Ketua RT`, `• Petugas`, `• Warga`) and optional notification bell on the right


## 6. Touch & Interaction

* Minimum touch target:
  * iOS: `44pt`
  * Android: `48dp`
* Use clear press feedback:
  * opacity change or subtle scale (`0.98`)
* Avoid hover-only interactions (mobile-first)


## 7. Navigation Patterns

* Use Tab + Stack hybrid (with Modal Bottom Sheets for secondary/detail actions)

### Tab Bar (Role-Specific Counts Observed in Figma)

* Bottom navigation (white surface, top `1px` border, active icon + label in Primary `#0D6E5B` with soft tint highlight)
* Max 5 items:
  * `apps/admin`: 3 items (`Dashboard`, `Analytic`, `Profil`)
  * `apps/leader`: 5 items (`Dashboard`, `Task`, `Iuran`, `Data Warga`, `Analytic`) — `Profil` accessible from header
  * `apps/resident`: 4 items (`Dashboard`, `Pengajuan`, `Pembayaran`, `History`) — `Profil` accessible from header
  * `apps/collector`: 4 items (`Dashboard`, `Task`, `Scan QRIS`, `Analytic`) — `Profil` accessible from header
* Icons + label

### Stack & Modals

* Push for full-screen drill-down (e.g., `Scan QRIS Login`, `Detail Pembayaran`)
* Modal Bottom Sheet (`20–24` top border radius, close `X` or `Batal` button) for CRUD forms (`Tambah Data RT`, `Tambah Data Warga`), detail confirmations (`Detail Pembayaran Tunai`, `Detail Pengajuan Acara`), QR display (`QRIS Titik Operasional`), and filters (`Status konfirmasi`, `Rentang waktu`, `Filter periode`)


## 8. Components

### 8.1 Button

Variants:

* Primary (filled `#0D6E5B`, white text)
* Secondary (outlined `#E5E7EB` border, dark text — e.g., `Batal`, `Tolak`)
* Ghost (text only / inline action links like `Edit / Hapus ›`, `Lihat detail ›`)
* Floating Action Button (`+` circular `#0D6E5B` button observed in `apps/admin` Dashboard and `apps/leader` Data Warga)

Rules:

* Height: `44–48`
* Border radius: `12` `[ESTIMATED]`
* Primary button uses Primary color (`#0D6E5B`)
* Disabled state: reduced opacity

### 8.2 Card

* Background: Surface (`#FFFFFF`)
* Radius: `16` `[ESTIMATED]`
* Padding: `16`
* Border: `1px` `#E5E7EB` with minimal/no shadow
* **KPI Summary Banner Card** (observed in all 4 apps): Dark teal (`#094D40` / `#0D6E5B`) rounded card (`16px` radius) with 2 or 3 equal-width metric columns and subtle vertical dividers

### 8.3 List Item

* Height: `56–72` (or multi-line detail cards for RT/Warga/Transaction items)
* Left: icon/avatar (e.g., initials badge `BS`, `SA`, `AW` in `Data Warga`, or `RT 03` chip in `Admin`)
* Right: status pill + chevron (`›`) or action link
* Divider: subtle `1px` `#E5E7EB`

### 8.4 Input

* Height: `44–48`
* Radius: `10–12`
* Border: `1px` (`#E5E7EB`)
* Focus: highlight with Primary color (`#0D6E5B`)
* Search Bar: Full-width rounded input with leading magnifying glass icon and placeholder text

### 8.5 Status Pill & Role Badge (Observed in Figma)

* Rounded pill (`999px` radius) with `10–11px` medium/semibold text
* Always pairs color with explicit Indonesian status text (`Lunas`, `Menunggu`, `Proses`, `Selesai`, `Belum`, `Aktif`, `Terjadwal`, `Ditolak`)


## 9. Motion

* Use subtle animations only
* Duration: `150–300ms`

### iOS feel

* spring-like transitions

### Android feel

* ease-in-out


## 10. Elevation & Shadow

Light mode:

* Prefer `1px` borders (`#E5E7EB`) over drop shadows; use very soft shadows only on Floating Action Buttons and Bottom Navigation Bar

Dark mode (if enabled later):

* Avoid shadows
* Use contrast (surface vs background)


## 11. Iconography

* Use consistent icon set (stroke-based outlined icons matching Lucide / Material Symbols Outlined)
* Stroke-based preferred
* Size:
  * Small: `16`
  * Default: `20–24`
  * Large: `28–32`


## 12. Accessibility

* Support dynamic font scaling
* Maintain sufficient contrast (especially white text on `#0D6E5B` / `#094D40` KPI cards)
* Avoid relying on color alone for meaning (all status indicators include text labels and/or checkmarks)


## 13. Platform Adaptation

### iOS

* More spacing
* More blur / translucency allowed

### Android

* Slightly denser layout
* Respect Material behaviors


## 14. Do / Don't

### Do

* Keep UI simple and task-focused (especially `apps/collector`)
* Maintain consistency across all 4 apps using shared `packages/design_system` tokens
* Use spacing system strictly

### Don't

* Mix too many colors (stick to Forest Teal + semantic status pills)
* Use inconsistent radius/spacing
* Overuse shadows or gradients


## 15. Theme Consistency Analysis (4-App Comparison)

### 15.1 Global Tokens Shared by All 4 Applications
* Identical Deep Forest Teal brand palette (`#0D6E5B` / `#094D40`), `#FFFFFF` card surfaces, `#E5E7EB` borders, and semantic status pill colors.
* Identical KPI Summary Banner card pattern at the top of `Dashboard` in all 4 apps.
* Identical Modal Bottom Sheet pattern for filters, confirmations, and CRUD forms.
* Identical dark QR Scanner viewfinder layout (`Scan QRIS Login` / `Scan QRIS · Mulai`).

### 15.2 Role-Specific Variations
* **Admin**: Username/Password login screen (`admin`/`admin` MVP); 3 bottom tabs (`Dashboard`, `Analytic`, `Profil`); `+` FAB on Dashboard for Area creation (`AreaID` + `CollectorID` QR generation).
* **Ketua RT (Leader)**: 5 bottom tabs (`Dashboard`, `Task`, `Iuran`, `Data Warga`, `Analytic`); day-grouped Pickup Task menu (Today & Future, max 5/day); simple Cash Deposit Handover sheet (`Serah Terima Kas`); unassigned `ResidentID` QR generator in `Data Warga`; 3-tab `Analytic`.
* **Warga (Resident)**: 4 bottom tabs; 4-step horizontal progress stepper on Dashboard; H-1 + 5-slot/day quota feedback on `Pengajuan`; Cash-only `Pembayaran` (`Transfer Bank` shown but disabled for MVP).
* **Petugas (Collector)**: 4 bottom tabs (`Dashboard`, `Task`, `Scan QRIS`, `Analytic`); 2-column KPI card; Today-only approved pickups; 2-step `Scan QRIS` (`01 Mulai`, `02 Selesai`) followed by live-camera Photo Proof (gallery disabled) and Volume Enum (`Small`, `Medium`, `Large`, `Extra Large`) selector; 1-tap Cash Handover confirmation.
* **All Roles**: Simple `Profil` screen (Role badge, Name, Area info, Logout) using standard `DESIGN.md` card/list conventions.

### 15.3 Visual Inconsistencies & Unresolved Design Decisions
1. **Color Palette Shift**: Baseline `DESIGN.md` used `#3B82F6` blue and included Dark Mode; the Figma exports use Forest Teal and Light Mode only. *(Resolved in favor of Figma; Dark Mode marked deferred).*
2. **Simple `Profil` Screen & MVP Additions**: `Profil` (all 4 roles), Collector Photo Proof + Volume Enum, Leader Day-Grouped Pickup Task, and Cash Deposit Handover use existing `DESIGN.md` card, bottom-sheet, and button tokens.
3. **Exact Hex & Font Metadata**: Exact hex codes and font family names cannot be extracted from flattened PDF text; values above are `[ESTIMATED]` from visual inspection.
