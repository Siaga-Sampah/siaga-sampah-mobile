# AGENTS.md — `apps/resident` (Warga)

> Supplements root `AGENTS.md`. Do not duplicate global monorepo rules here.

## Role & Scope
- **App**: Warga / Resident (`RESIDENT`)
- **Source**: `docs/requirements/requirements.md` (`FR-RESIDENT-*`), `docs/reference/Role_Resident.png`, Approved MVP Decisions

## Navigation (4-Tab Bottom Nav + Header `Profil`)
1. `Dashboard` (`RES-03`) — 3-column KPI, approval notification banner, active request 4-step stepper (`Diajukan` -> `Ditinjau` -> `Terjadwal` -> `Selesai`), other requests, and `Buat pengajuan baru` CTA.
2. `Pengajuan` (`RES-04`) — Event pickup form (`Jenis acara`, `Tanggal`, `Waktu`, `Catatan tambahan`) enforcing **H-1 minimum date** and **max 5 requests/day** per RT quota.
3. `Pembayaran` (`RES-05`) — Monthly dues card (`Rp25.000`) with **Cash (`Tunai`) only** (`Transfer Bank` shown but disabled for MVP).
4. `History` (`RES-06`) — Paid cash dues history with year filter and `Detail Pembayaran` (`Download Struk Pembayaran`).
- **Auth**: `Login Warga` -> `Scan ResidentID` (`RES-01`) -> `Lengkapi Data Warga` (`RES-02` on first login: input Name & Block/Address).
- **Profil** (`RES-07`): Simple screen with Role label (`Warga`), editable Name & Block/Address, Area info, Logout.

## Role-Specific Rules
- **Strict Data Isolation**: Residents can only view their own household's requests, dues, and receipts.
- **H-1 & 5/Day Quota**: Block same-day/past dates in date picker and surface clear quota-full message when 5/5 slots for a date are taken.
