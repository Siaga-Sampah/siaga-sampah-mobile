# AGENTS.md — `apps/admin` (Administrator)

> Supplements root `AGENTS.md`. Do not duplicate global monorepo rules here.

## Role & Scope
- **App**: Administrator (`ADMIN`)
- **Source**: `docs/requirements/requirements.md` (`FR-ADMIN-*`), `docs/reference/Role_Admin.png`, Approved MVP Decisions

## Navigation (3-Tab Bottom Nav)
1. `Dashboard` (`ADM-02`, `ADM-03`) — 3-column KPI (`Jumlah RT`, `Ketua RT Aktif`, `Total Warga`), searchable Area list, `+` FAB, and bottom sheets for `Tambah/Edit Area` (`RT No`, `RW No`, `Kelurahan`, `Kecamatan`, `City`) that auto-generate **`AreaID`** & **`CollectorID`** UUID QR codes.
2. `Analytic` (`ADM-04`) — Cross-RT `Operasional` and `Setoran RT` charts and recapitulations.
3. `Profil` (`ADM-05`) — Simple profile screen with Role label (`Administrator`), Name, and Logout.
- **Auth**: `Login Administrator` (`ADM-01`) using hardcoded `admin` / `admin` for MVP.

## Role-Specific Rules
- **No Leader/Collector Name Entry**: Admin creates Areas without entering Leader or Collector names; each role sets their own name in Profile after QR sign-in. Ketua RT fields shown in the Figma `Tambah Data RT` design are intentionally ignored (`FR-ADMIN-002`, `OQ-002`).
- **No Resident Management**: Resident data is managed by Leader (`apps/leader`), not Admin.
- **Multi-Collector Schema**: Generate 1 `CollectorID` per Area in MVP, while keeping `collectorIds` as a list in the `Area` domain model for future multi-collector support.
