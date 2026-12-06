# Open Questions, Conflicts & Approved Decisions

> This document tracks all conflicts identified between `Laporan_Konsep.pdf` and the Figma-exported PDFs, along with their **stakeholder-approved resolutions** for MVP.

---

## 1. Resolved Decisions (Approved for MVP)

### `OQ-001` — Single App vs Four Independent Applications — **RESOLVED**
- **Decision**: Build **4 independent Flutter applications** (`apps/collector`, `apps/leader`, `apps/resident`, `apps/admin`) sharing packages via Melos.

### `OQ-002` — Onboarding, Area Creation & QR Hierarchy — **RESOLVED**
- **Decision**:
  - **Admin** logs in with hardcoded `admin` / `admin` (MVP), creates **Area** (`RT No`, `RW No`, `Kelurahan`, `Kecamatan`, `City`) without entering Leader/Collector names, and generates **`AreaID`** (UUID QR) and **`CollectorID`** (UUID QR; 1 for MVP, schema ready for multiple).
  - **Leader** scans `AreaID` to sign in (auto-bound to Area), sets own Name in Profile, places `AreaID` physically in the RT, and generates unassigned **`ResidentID`** (UUID QR) for offline resident onboarding.
  - **Collector** scans `CollectorID` to sign in (auto-bound to Area) and sets own Name in Profile.
  - **Resident** scans `ResidentID` to sign in (auto-bound to Area), then inputs their own **Name & Block/Address**, which automatically adds them to Leader's Resident List.

### `OQ-003` — Collector Photo Proof & Volume Categorization — **RESOLVED**
- **Decision**:
  - `01 Mulai`: Scan `AreaID` QR + **Live Camera Photo** (`Foto Gerobak Awal`, gallery disabled).
  - `02 Selesai`: Scan `AreaID` QR + **Live Camera Photo** (`Foto Hasil Angkut`, gallery disabled) + **Estimated Volume Enum** (`Small`, `Medium`, `Large` based on vehicle/load category, replacing raw `kg` weight input).

### `OQ-004` — Pickup Approval & H-1 / 5-per-Day Quota — **RESOLVED**
- **Decision**:
  - **Resident**: Enforce **H-1 minimum date** and max **5 requests/day** per RT on `Pengajuan`.
  - **Leader**: Owns standalone **Pickup Approval** menu (`Approval`), displaying requests grouped by day (**Today & Future** only; past hidden), tap to view detail -> **Approve / Reject**.
  - **Collector**: Displays **Today's approved** pickup requests only (past & future hidden).

### `OQ-005` — Dues Payment & Cash Deposit Handover — **RESOLVED**
- **Decision**:
  - **Cash (`Tunai`) only** for MVP (`Transfer Bank` hidden/disabled on Resident `Pembayaran`).
  - **Resident -> Leader**: Leader confirms resident cash payments (`Konfirmasi Lunas` / `Tolak`).
  - **Leader -> Collector**: Include simple **Cash Deposit Handover** (`Serah Terima Kas`: Leader inputs nominal + photo proof -> `MENUNGGU_KONFIRMASI`; Collector taps 1-tap `Konfirmasi Setoran` -> `SELESAI_DISETOR`).

### `OQ-006` — Collector Account Management — **RESOLVED**
- **Decision**: Admin manages Areas & `CollectorID`/`AreaID` generation; Leader manages Residents via `ResidentID` QR generation.

### `OQ-007` — Missing `Profil` Screen Across Roles — **RESOLVED**
- **Decision**: Add a simple `Profil` screen to all 4 apps displaying Role label, Name (editable for Leader/Collector/Resident), Area info, and Logout.

---

## 2. Minor Remaining Items (Non-Blocking for MVP)

### `OQ-008` — Exact Hex Colors & Font Family
- Figma PDFs are flattened visual exports without CSS/token metadata. All hex colors (`#0D6E5B`, `#094D40`, `#F4F7F6`, etc.) and font family in `DESIGN.md` are marked `[ESTIMATED]`.
- **Action**: Proceed with `[ESTIMATED]` tokens in `packages/design_system` for MVP; fine-tune later if raw Figma tokens are exported.

### `OQ-009` — "QRIS" Label vs "QR Code"
- Figma labels login and checkpoint QR codes as `QRIS`. Keep UI copy aligned with Figma (`QRIS`) unless stakeholder requests renaming to `QR Code` later.

---

## 3. Architectural Assumptions (MVP)
1. **Cross-Role Mock Data**: Because the 4 apps run as independent executables without a backend in MVP, each app boots with realistic seeded Indonesian mock data (`RT 03 / RW 02 · Kel. Melati`, etc.). Cross-role transitions are verified deterministically via shared tests in `packages/shared`.
2. **Dark Mode Deferred**: Light Mode is implemented per Figma; Dark Mode tokens in `DESIGN.md` remain structural placeholders.
