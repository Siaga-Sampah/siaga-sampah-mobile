# API Contract — Pickup Requests (`/v1/pickup-requests`)

> Shared conventions: [README.md](README.md). Additional/event pickup workflow (`OQ-004`, `FR-LEADER-003`, `FR-RESIDENT-002`, `FR-COLLECTOR-001`).  
> Domain source: `PickupRequestRepository`, `PickupRequest`, `PickupStatus` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/pickup-requests` | Filter Area requests by date/status | admin, leader |
| `GET` | `/v1/pickup-requests/mine` | Caller's own requests | resident |
| `GET` | `/v1/pickup-requests/today` | Today + `scheduled` tasks for the Collector | collector |
| `GET` | `/v1/pickup-requests/count` | Request count for a date (quota feedback) | resident, leader |
| `POST` | `/v1/pickup-requests` | Submit a new request (H-1 + quota) | resident |
| `POST` | `/v1/pickup-requests/{id}/approve` | `submitted`/`reviewed` → `scheduled` | leader |
| `POST` | `/v1/pickup-requests/{id}/reject` | → `rejected` (optional reason) | leader |
| `POST` | `/v1/pickup-requests/{id}/cancel` | `scheduled` → `rejected` (reason required) | collector |

---

## Pickup request object

```json
{
  "id": "50000000-0000-4000-8000-000000000001",
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "resident_id": "30000000-0000-4000-8000-000000000001",
  "resident_name": "Budi Santoso",
  "address": "Blok A2 No. 05",
  "event_type": "Pernikahan",
  "pickup_date": "2026-12-11",
  "pickup_time": "08:00",
  "notes": "Sampah sisa acara sekitar 5 kantong.",
  "status": "scheduled",
  "created_at": "2026-12-09T10:12:00+07:00",
  "reviewed_at": "2026-12-09T15:30:00+07:00",
  "rejection_reason": null
}
```

`status` values: `submitted`, `reviewed`, `scheduled`, `completed`, `rejected`. `pickup_time` is `HH:mm` local time; the app renders `08.00 WIB`.

---

## 1. `GET /v1/pickup-requests`

Leader's `Task` screen shows **Today & Future** only (`from` defaults to today); past requests are hidden unless `from` is explicitly set.

```http
GET /v1/pickup-requests?area_id=a1000000-0000-4000-8000-000000000003&from=2026-12-10&status=scheduled&page=1&per_page=20
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `area_id` | UUID | Required for leader; must match token `area_id`. |
| `status` | enum | Optional, one value from the status list. |
| `from`, `to` | `YYYY-MM-DD` | Inclusive range on `pickup_date`. Leader default `from = today`. |
| `page`, `per_page` | integer | Pagination, defaults `1` / `20`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "50000000-0000-4000-8000-000000000001",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "resident_id": "30000000-0000-4000-8000-000000000001",
      "resident_name": "Budi Santoso",
      "address": "Blok A2 No. 05",
      "event_type": "Pernikahan",
      "pickup_date": "2026-12-10",
      "pickup_time": "08:00",
      "notes": null,
      "status": "scheduled",
      "created_at": "2026-12-08T10:12:00+07:00",
      "reviewed_at": "2026-12-08T15:30:00+07:00",
      "rejection_reason": null
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 4, "total_pages": 1 }
}
```

Sorted by `pickup_date` ascending, then `pickup_time` ascending (day-grouped UI).

---

## 2. `GET /v1/pickup-requests/mine`

Resident's `Pengajuan`/`Dashboard` history. No `resident_id` is accepted — the caller comes from the token.

```http
GET /v1/pickup-requests/mine?page=1&per_page=20
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "50000000-0000-4000-8000-000000000003",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "resident_id": "30000000-0000-4000-8000-000000000001",
      "resident_name": "Budi Santoso",
      "address": "Blok A2 No. 05",
      "event_type": "Pengajian",
      "pickup_date": "2026-12-12",
      "pickup_time": "09:00",
      "notes": "Mohon diambil pagi.",
      "status": "submitted",
      "created_at": "2026-12-09T11:00:00+07:00",
      "reviewed_at": null,
      "rejection_reason": null
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 1, "total_pages": 1 }
}
```

Sorted by `pickup_date` descending. The 4-step dashboard progress is derived from `status`: `submitted → reviewed → scheduled → completed`; `rejected` shows the rejection banner.

---

## 3. `GET /v1/pickup-requests/today`

Collector's `Task` and `Dashboard`: **only** `pickup_date == today` **and** `status == scheduled`. Past/future/rejected items must never appear.

```http
GET /v1/pickup-requests/today?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "50000000-0000-4000-8000-000000000001",
      "resident_name": "Budi Santoso",
      "address": "Blok A2 No. 05",
      "event_type": "Pernikahan",
      "pickup_date": "2026-12-10",
      "pickup_time": "08:00",
      "status": "scheduled"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 1, "total_pages": 1 }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `403` | `permission_denied` | `area_id` differs from the Collector's Area. |

---

## 4. `GET /v1/pickup-requests/count`

Powers the "max 5 per day" quota feedback on `Pengajuan`. The count includes **all statuses, including rejected** — releasing a rejected slot is not allowed.

```http
GET /v1/pickup-requests/count?area_id=a1000000-0000-4000-8000-000000000003&date=2026-12-11
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": { "date": "2026-12-11", "count": 3, "limit": 5, "remaining": 2 }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Missing/invalid `area_id` or `date`. |
| `403` | `permission_denied` | Area outside caller's scope. |

---

## 5. `POST /v1/pickup-requests`

Resident submits a request. `area_id`, `resident_id`, `resident_name`, and `address` are derived from the token's profile — do not send them.

### Request

```http
POST /v1/pickup-requests
Authorization: Bearer <access_token>
Content-Type: application/json
Idempotency-Key: 9f1c7e2a-4b6d-4a09-8e11-2c3d4e5f6a7b
```

```json
{
  "event_type": "Pernikahan",
  "pickup_date": "2026-12-11",
  "pickup_time": "08:00",
  "notes": "Sampah sisa acara sekitar 5 kantong."
}
```

### Response `201 Created`

```json
{
  "data": {
    "id": "50000000-0000-4000-8000-000000000005",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "resident_id": "30000000-0000-4000-8000-000000000001",
    "resident_name": "Budi Santoso",
    "address": "Blok A2 No. 05",
    "event_type": "Pernikahan",
    "pickup_date": "2026-12-11",
    "pickup_time": "08:00",
    "notes": "Sampah sisa acara sekitar 5 kantong.",
    "status": "submitted",
    "created_at": "2026-12-10T09:41:00+07:00",
    "reviewed_at": null,
    "rejection_reason": null
  }
}
```

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `event_type` | string | yes | Trimmed, non-empty (`Jenis acara wajib diisi.`). |
| `pickup_date` | `YYYY-MM-DD` | yes | **Must be >= today + 1 day** (H-1). Today or past → `400 validation_error`. |
| `pickup_time` | `HH:mm` | yes | Non-empty, 24-hour (`Waktu pengambilan wajib diisi.`). |
| `notes` | string \| null | no | Trimmed; empty becomes `null`. |

- Quota: if `count(area_id, pickup_date) >= 5`, return `422 quota_exceeded` with message `Kuota pengajuan 5 per hari sudah penuh.`
- The caller must have `profile_complete = true`, else `403 permission_denied`.
- Initial status is always `submitted`; clients cannot set `status`.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Empty fields, bad date format, or H-1 violation (`details.pickup_date`). |
| `403` | `permission_denied` | Resident not bound to an Area / incomplete profile. |
| `404` | `not_found` | Resident account missing. |
| `422` | `quota_exceeded` | 5 requests already exist for that Area and date. |

---

## 6. `POST /v1/pickup-requests/{id}/approve`

Leader `Terima`. No request body.

```http
POST /v1/pickup-requests/50000000-0000-4000-8000-000000000003/approve
Authorization: Bearer <access_token>
```

### Response `200 OK`

Request object with `status: "scheduled"`, `reviewed_at` set to now.

### Rules & validation

- Allowed source statuses: `submitted`, `reviewed`. Any other status → `409 conflict` (`Pengajuan tidak dapat diterima.`).
- Request must belong to the Leader's Area, else `403 permission_denied`.
- After approval, the request becomes visible to the Collector **only on its `pickup_date`** (§3).

---

## 7. `POST /v1/pickup-requests/{id}/reject`

Leader `Tolak`.

### Request

```json
{ "reason": "Jadwal bentrok dengan pengangkutan rutin." }
```

`reason` is optional; empty string becomes `null`.

### Response `200 OK`

Request object with `status: "rejected"`, `reviewed_at` now, `rejection_reason` set.

### Rules & validation

- `completed` cannot be rejected → `409 conflict` (`Pengajuan sudah selesai.`).
- A rejected request **still counts** toward the 5/day quota.
- Must belong to the Leader's Area, else `403`.

---

## 8. `POST /v1/pickup-requests/{id}/cancel`

Collector cancels a task; a reason is mandatory (`FR-COLLECTOR-006`).

### Request

```json
{ "reason": "Area ditutup karena hujan deras." }
```

### Response `200 OK`

Request object with `status: "rejected"` and `rejection_reason` set.

### Rules & validation

- Only `scheduled` requests can be cancelled, else `409 conflict` (`Hanya tugas terjadwal yang dapat dibatalkan.`).
- `reason` is required and trimmed; empty → `400 validation_error` with `details.reason`.
- Must be a task in the Collector's Area, else `403`.

---

## 9. Status transition map

| From | Action | To | Actor |
| :--- | :--- | :--- | :--- |
| `submitted` | `approve` | `scheduled` | leader |
| `submitted` | `reject` | `rejected` | leader |
| `reviewed` | `approve` | `scheduled` | leader |
| `reviewed` | `reject` | `rejected` | leader |
| `scheduled` | `cancel` | `rejected` | collector |
| `scheduled` | (field execution) | `completed` | system/collector — set by the backend when the linked scan finishes; no public endpoint in MVP |
