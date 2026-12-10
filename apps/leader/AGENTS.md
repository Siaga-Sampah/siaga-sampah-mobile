# AGENTS.md — `apps/leader` (Ketua RT)

> Supplements root `AGENTS.md`. Do not duplicate global monorepo rules here.

## Role & Scope
- **App**: Ketua RT / Neighborhood Committee (`NEIGHBORHOOD_COMMITTEE`)
- **Source**: `docs/requirements/requirements.md` (`FR-LEADER-*`), `docs/reference/Role_Leader.png`, Approved MVP Decisions

## Navigation (5-Tab Bottom Nav + Header `Profil`)
1. `Dashboard` (`LDR-02`, `LDR-06`) — 3-column KPI, `Konfirmasi pembayaran tunai` (`Konfirmasi Lunas` / `Tolak`), `AreaID` QR viewer, and `Serah Terima Kas` handover sheet (nominal + photo proof -> `MENUNGGU_KONFIRMASI`).
2. `Task` (`LDR-03`) — Standalone **Pickup Task** menu grouped by day for **Today & Future** requests only (past requests hidden), max 5/day per RT, tap to view detail -> `Terima` / `Tolak`.
3. `Iuran` (`LDR-04`) — Monthly RT cash dues monitoring with status (`Semua`, `Belum`, `Lunas`), month, and year filters.
4. `Data Warga` (`LDR-05`) — Generate unassigned **`ResidentID`** (UUID QR) without pre-entering Name/Address; display list of Residents who have signed in via `ResidentID`, and edit resident data with `Nama`, `Jumlah Keluarga`, and `Alamat` only (no `NIK KK` / `No HP` in MVP).
5. `Analytic` (`LDR-07`) — 3 sub-tabs: `Iuran Bulanan`, `Pengambilan`, and `Volume Sampah`.
- **Auth**: `Login Ketua RT` -> `Scan AreaID` (`LDR-01`).
- **Profil** (`LDR-08`): Simple screen with Role label (`Ketua RT`), editable Name, Area info, Logout.

## Role-Specific Rules
- **Area Scoping**: All lists, KPIs, and `ResidentID` QRs are scoped to the Area bound by scanning `AreaID`.
- **Cash-Only Dues**: Only cash (`Tunai`) confirmations and Leader -> Collector cash handovers are in MVP scope.
