# AGENTS.md — `apps/collector` (Petugas)

> Supplements root `AGENTS.md`. Do not duplicate global monorepo rules here.

## Role & Scope
- **App**: Petugas / Waste Collector (`GARBAGE_COLLECTOR`)
- **Source**: `docs/requirements/requirements.md` (`FR-COLLECTOR-*`), `docs/reference/Role_Collector.png`, Approved MVP Decisions

## Navigation (4-Tab Bottom Nav + Header `Profil`)
1. `Dashboard` (`COL-02`) — 2-column KPI (`Bukti scan`, `Volume Terangkut`), **Today's approved** pickup requests only (hide past & future), `Daftar bukti scan` with date/status filters, and pending `Setoran Kas` confirmation banner (`COL-04`).
2. `Task` (`COL-07`) — Today's assigned/approved pickup tasks, task detail, and cancellation with a required reason.
3. `Scan QRIS` (`COL-03`) — Two-stage selector (`01 Mulai`, `02 Selesai`) scanning `AreaID` QR:
   - `01 Mulai`: Scan `AreaID` + **Live Camera Photo** (`Foto Gerobak Awal`, gallery disabled).
   - `02 Selesai`: Scan `AreaID` + **Live Camera Photo** (`Foto Hasil Angkut`, gallery disabled) + **Estimated Volume Enum** (`Small` = 120 L, `Medium` = 320 L, `Large` = 450 L, `Extra Large` = 800 L).
4. `Analytic` (`COL-05`) — `Iuran Bulanan` and `Pengambilan` sub-tabs with period filters.
- **Auth**: `Login Petugas` -> `Scan CollectorID` (`COL-01`).
- **Profil** (`COL-06`): Simple screen with Role label (`Petugas`), editable Name, Area info, Logout.

## Role-Specific Rules
- **Ultra-Minimalist UX**: Large tap targets, clear stage numbers (`01`, `02`), and 1-tap `Konfirmasi Setoran` (`SELESAI_DISETOR`).
- **Camera-Only Proof**: Disable gallery upload on arrival/completion photos.
- **Today-Only Pickups**: Never display previous or future days' pickup requests in Collector UI.
