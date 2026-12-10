# API Contract — Collection Scans (`/v1/collection-scans`)

> Shared conventions: [README.md](README.md). Collector two-stage validation (`OQ-003`, `FR-COLLECTOR-002`, `FR-COLLECTOR-003`).  
> Domain source: `CollectionScanRepository`, `CollectionScan`, `CollectionStatus`, `EstimatedVolume`, `WasteCategory` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/collection-scans` | Scan proof list with date filter | admin, leader, collector |
| `GET` | `/v1/collection-scans/active` | In-progress scan (if any) | collector |
| `POST` | `/v1/collection-scans/start` | `01 Mulai` — scan `AreaID` + arrival photo | collector |
| `POST` | `/v1/collection-scans/{id}/complete` | `02 Selesai` — clean-site photo + volume | collector |

---

## Collection scan object

```json
{
  "id": "60000000-0000-4000-8000-000000000001",
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "collector_id": "20000000-0000-4000-8000-000000000002",
  "started_at": "2026-12-10T07:00:00+07:00",
  "arrival_photo_path": "proofs/2026-12/arrival-01.jpg",
  "completed_at": "2026-12-10T08:05:00+07:00",
  "completion_photo_path": "proofs/2026-12/completion-01.jpg",
  "estimated_volume": "large",
  "volume_liters": 450,
  "volume_cubic_meters": 0.45,
  "dominant_category": "organic",
  "status": "completed"
}
```

- `status`: `in_progress` | `completed`.
- `estimated_volume`: `small` (120 L) | `medium` (320 L) | `large` (450 L) | `extra_large` (800 L).
- `dominant_category`: `organic` | `inorganic` | `mixed` | `null`.
- `volume_cubic_meters` is derived (`volume_liters / 1000`) for analytics convenience.

---

## 1. `GET /v1/collection-scans`

```http
GET /v1/collection-scans?area_id=a1000000-0000-4000-8000-000000000003&date=2026-12-10&status=completed&page=1&per_page=20
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `area_id` | UUID | Required; non-admin callers are restricted to their own Area. |
| `date` | `YYYY-MM-DD` | Optional; filters on `completed_at` when present, else `started_at`. |
| `status` | enum | Optional: `in_progress` / `completed`. |
| `page`, `per_page` | integer | Pagination, defaults `1` / `20`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "60000000-0000-4000-8000-000000000001",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "collector_id": "20000000-0000-4000-8000-000000000002",
      "started_at": "2026-12-10T07:00:00+07:00",
      "arrival_photo_path": "proofs/2026-12/arrival-01.jpg",
      "completed_at": "2026-12-10T08:05:00+07:00",
      "completion_photo_path": "proofs/2026-12/completion-01.jpg",
      "estimated_volume": "large",
      "volume_liters": 450,
      "volume_cubic_meters": 0.45,
      "dominant_category": "organic",
      "status": "completed"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 2, "total_pages": 1 }
}
```

Sorted by `started_at` descending.

---

## 2. `GET /v1/collection-scans/active`

Used by the app to resume an unfinished `01 Mulai` task. Absence of an active scan is a normal state, not an error.

```http
GET /v1/collection-scans/active?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response `200 OK` (none active)

```json
{ "data": null }
```

### Response `200 OK` (active)

```json
{
  "data": {
    "id": "60000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "started_at": "2026-12-10T09:00:00+07:00",
    "arrival_photo_path": "proofs/2026-12/arrival-02.jpg",
    "completed_at": null,
    "completion_photo_path": null,
    "estimated_volume": null,
    "volume_liters": null,
    "volume_cubic_meters": null,
    "dominant_category": null,
    "status": "in_progress"
  }
}
```

`collector_id` comes from the token; the `area_id` query param must match it, else `403 permission_denied`.

---

## 3. `POST /v1/collection-scans/start`

`01 Mulai`: validates the scanned `AreaID` and captures `Foto Gerobak Awal`. The `collector_id` is derived from the Bearer token.

### Request

```http
POST /v1/collection-scans/start
Authorization: Bearer <access_token>
Content-Type: application/json
Idempotency-Key: 2c8b1d0e-7a3f-4c91-b5d2-6e7f8a9b0c1d
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "area_qr_code": "area:b1000000-0000-4000-8000-000000000003",
  "arrival_photo_path": "proofs/2026-12/arrival-02.jpg"
}
```

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `area_id` | UUID | yes | Area where collection starts. |
| `area_qr_code` | string | no | Raw `area:<uuid>` scanned on device; when present, backend verifies it resolves to `area_id` → mismatch is `400 validation_error`. |
| `arrival_photo_path` | string | yes | Non-empty path/key of the **live camera** photo (gallery disabled, `NFR-SEC-001`). |

### Response `201 Created`

```json
{
  "data": {
    "id": "60000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "started_at": "2026-12-10T09:00:00+07:00",
    "arrival_photo_path": "proofs/2026-12/arrival-02.jpg",
    "completed_at": null,
    "completion_photo_path": null,
    "estimated_volume": null,
    "volume_liters": null,
    "volume_cubic_meters": null,
    "dominant_category": null,
    "status": "in_progress"
  }
}
```

### Rules & validation

- Only one active scan per `(collector_id, area_id)`; a second start returns `409 conflict` (`Masih ada tugas yang sedang berlangsung.`).
- Unknown Area → `404 not_found`; `area_id` outside the Collector's Area → `403 permission_denied`.
- Initial status is always `in_progress`; clients cannot set it.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Missing/empty `arrival_photo_path`, malformed `area_qr_code`, or QR/Area mismatch (`Foto gerobak awal wajib diambil.`). |
| `403` | `permission_denied` | Area outside the Collector's scope. |
| `404` | `not_found` | Area or Collector account unknown. |
| `409` | `conflict` | An in-progress scan already exists. |

---

## 4. `POST /v1/collection-scans/{id}/complete`

`02 Selesai`: clean-site photo + volume category. Ends the scan (`completed`).

### Request

```http
POST /v1/collection-scans/60000000-0000-4000-8000-000000000002/complete
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "completion_photo_path": "proofs/2026-12/completion-02.jpg",
  "estimated_volume": "extra_large",
  "volume_liters": 780,
  "dominant_category": "mixed"
}
```

### Response `200 OK`

```json
{
  "data": {
    "id": "60000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "collector_id": "20000000-0000-4000-8000-000000000002",
    "started_at": "2026-12-10T09:00:00+07:00",
    "arrival_photo_path": "proofs/2026-12/arrival-02.jpg",
    "completed_at": "2026-12-10T10:12:00+07:00",
    "completion_photo_path": "proofs/2026-12/completion-02.jpg",
    "estimated_volume": "extra_large",
    "volume_liters": 780,
    "volume_cubic_meters": 0.78,
    "dominant_category": "mixed",
    "status": "completed"
  }
}
```

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `completion_photo_path` | string | yes | Non-empty live-camera photo path (`Foto hasil angkut wajib diambil.`). |
| `estimated_volume` | enum | yes | `small` / `medium` / `large` / `extra_large` (snake_case). |
| `volume_liters` | integer | no | Custom liters; if omitted, defaults to the category capacity (120/320/450/800). |
| `dominant_category` | enum | no | `organic` / `inorganic` / `mixed`; `null` allowed. |

- Only `in_progress` scans can be completed; otherwise `409 conflict` (`Tugas sudah selesai.`).
- Unknown scan ID → `404 not_found`; scan outside the Collector's Area → `403 permission_denied`.
- `completed_at` is set server-side; clients cannot set timestamps or `status`.
- `area_qr_code` may also be sent/verified here exactly as in §3 (stage `02 Selesai` also scans `AreaID`).

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Missing photo, unknown enum value, or invalid `volume_liters` (`<= 0`). |
| `403` | `permission_denied` | Scan belongs to another Area/Collector. |
| `404` | `not_found` | Scan ID unknown. |
| `409` | `conflict` | Scan already completed. |

---

## 5. Two-stage sequence

```mermaid
sequenceDiagram
    participant C as Collector app
    participant API as API
    C->>API: POST /collection-scans/start {area_id, area_qr_code, arrival_photo_path}
    API-->>C: 201 {id, status:"in_progress"}
    Note over C: 01 Mulai — live camera photo only
    C->>API: POST /collection-scans/{id}/complete {completion_photo_path, estimated_volume, volume_liters?, dominant_category?}
    API-->>C: 200 {status:"completed", volume_liters, volume_cubic_meters}
    Note over C: 02 Selesai — live camera photo + volume enum
```
