# Siaga Sampah (SMPKL)

**Sistem Manajemen & Pelaporan Kebersihan Lingkungan** — A micro-scale public service digitalization platform for neighborhood-level (*Rukun Tetangga* / RT) waste collection management and monthly sanitation dues (*iuran*) transparency.

Siaga Sampah replaces informal coordination and manual paper ledgers with structured, QR-verified workflows and clear financial tracking across four roles.

---

## Core Features

- **QR-Based Onboarding & Access**: Area (`AreaID`), Collector (`CollectorID`), and Resident (`ResidentID`) UUID QR codes for fast, low-friction setup.
- **Verified Waste Collection**: Start and finish `AreaID` QR scans paired with live camera photo proof and estimated volume categorization (`Small` = 120 L, `Medium` = 320 L, `Large` = 450 L, `Extra Large` = 800 L).
- **Additional Pickup Requests**: Residents submit event/extra pickup requests (H-1 rule, up to 5 requests/day per RT) with Leader approval and Collector daily task views.
- **Sanitation Dues (*Iuran*) Transparency**: End-to-end cash dues tracking from Resident payment confirmation (`Lunas`) to Leader-to-Collector cash deposit handover (`SELESAI_DISETOR`).
- **Operational & Financial Analytics**: Per-RT and cross-RT insights on collection performance, waste volume, and monthly dues.

---

## User Roles

| Role | Responsibility |
| :--- | :--- |
| **Administrator** | Create/manage RT areas, issue `AreaID` & `CollectorID` QR codes, and monitor cross-RT analytics. |
| **Ketua RT (Leader)** | Generate `ResidentID` QR codes, approve/reject pickup requests, confirm cash dues, and submit cash deposit handovers. |
| **Warga (Resident)** | Submit H-1 additional pickup requests, track request status, and view cash dues & payment receipts. |
| **Petugas (Collector)** | Scan `AreaID` with live photo proof & volume on collection, view today's approved pickups, and confirm cash deposits. |

---

## Repositories

| Repository | Description | Link |
| :--- | :--- | :--- |
| **`siaga-sampah-service`** | Backend service & API | [github.com/Siaga-Sampah/siaga-sampah-service](https://github.com/Siaga-Sampah/siaga-sampah-service) |
| **`siaga-sampah-mobile`** | Mobile applications for Android & iOS (Flutter modular monorepo) | [github.com/Siaga-Sampah/siaga-sampah-mobile](https://github.com/Siaga-Sampah/siaga-sampah-mobile) |
