# API Contract — Area / RT (`/v1/areas`)

> Shared conventions: [README.md](README.md). Admin-only feature (`FR-ADMIN-002`, `FR-ADMIN-003`).  
> Domain source: `AreaRepository`, `Area` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/areas` | Searchable, paginated Area list | admin |
| `GET` | `/v1/areas/{id}` | Area detail | admin |
| `GET` | `/v1/areas/validate` | Validate an `AreaID` / `CollectorID` QR and return its Area | admin |
| `POST` | `/v1/areas` | Create Area + generate QRs | admin |
| `PATCH` | `/v1/areas/{id}` | Edit Area fields / active flag | admin |
| `DELETE` | `/v1/areas/{id}` | Soft-delete Area | admin |
| `POST` | `/v1/areas/{id}/qr/regenerate` | Regenerate both QR codes | admin |

---

## 1. `GET /v1/areas`

### Request

```http
GET /v1/areas?page=1&per_page=20&search=Melati&is_active=true
Authorization: Bearer <access_token>
```

| Query param | Type | Default | Rule |
| :--- | :--- | :--- | :--- |
| `page` | integer | `1` | `>= 1`. |
| `per_page` | integer | `20` | `1..100`. |
| `search` | string | — | Case-insensitive match on `rt_no`, `rw_no`, `kelurahan`, `kecamatan`, `city`. |
| `is_active` | boolean | — | `true` / `false`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "a1000000-0000-4000-8000-000000000003",
      "rt_no": "03",
      "rw_no": "02",
      "kelurahan": "Melati",
      "kecamatan": "Sukamaju",
      "city": "Kota Bekasi",
      "area_qr": "area:b1000000-0000-4000-8000-000000000003",
      "collector_qrs": [
        "collector:c1000000-0000-4000-8000-000000000003"
      ],
      "is_active": true,
      "created_at": "2026-12-01T07:00:00+07:00"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 3, "total_pages": 1 }
}
```

> `area_qr` / `collector_qrs` are **raw QR payloads** (`<type>:<uuid>`), ready to render with `qr_flutter`. The ERD stores only the UUID part in `areas.area_qr` and `user_collectors.collector_qr`.

---

## 2. `GET /v1/areas/{id}`

### Request

```http
GET /v1/areas/a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": {
    "id": "a1000000-0000-4000-8000-000000000003",
    "rt_no": "03",
    "rw_no": "02",
    "kelurahan": "Melati",
    "kecamatan": "Sukamaju",
    "city": "Kota Bekasi",
    "area_qr": "area:b1000000-0000-4000-8000-000000000003",
    "collector_qrs": [
      "collector:c1000000-0000-4000-8000-000000000003"
    ],
    "is_active": true,
    "created_at": "2026-12-01T07:00:00+07:00"
  }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `404` | `not_found` | Area ID unknown or soft-deleted. |

---

## 3. `GET /v1/areas/validate`

Validates a scanned QR string and resolves it to an Area. A **well-formed but unrecognized** QR is a normal validation outcome: it returns `200 OK` with `valid: false` (not an error envelope), so the client can show inline feedback. Only a **malformed** payload is an HTTP error. Role login itself uses `POST /v1/auth/qr/login`.

### Request

```http
GET /v1/areas/validate?qr_code=area%3Ab1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `qr_code` | string | Required. Raw `<type>:<uuid>`; accepted types: `area`, `collector`. |

### Success — `200 OK`

```json
{
  "data": {
    "valid": true,
    "qr_type": "area",
    "area": {
      "id": "a1000000-0000-4000-8000-000000000003",
      "rt_no": "03",
      "rw_no": "02",
      "kelurahan": "Melati",
      "kecamatan": "Sukamaju",
      "city": "Kota Bekasi",
      "area_qr": "area:b1000000-0000-4000-8000-000000000003",
      "collector_qrs": [
        "collector:c1000000-0000-4000-8000-000000000003"
      ],
      "is_active": true,
      "created_at": "2026-12-01T07:00:00+07:00"
    }
  }
}
```

A `collector:` QR resolves to the same object — the Area that collector belongs to.

### Failure — `200 OK` with `valid: false`

```json
{
  "data": {
    "valid": false,
    "qr_type": "resident",
    "area": null,
    "reason": "unsupported_qr_type",
    "message": "QR bukan AreaID / CollectorID yang dikenali."
  }
}
```

`reason` values: `unsupported_qr_type` (e.g. `resident:` / `operation:`), `qr_not_found` (UUID not assigned to any Area), `area_inactive` (Area soft-deleted or `is_active = false`).

### Failure — malformed payload `400 Bad Request`

```json
{
  "error": {
    "code": "validation_error",
    "message": "Kode QR tidak valid.",
    "details": {
      "qr_code": ["Format QR harus <type>:<uuid>."]
    },
    "trace_id": "01JFH8Z3K9M2P4R7T5V6W8Y0AB"
  }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `200` | — | Well-formed QR, but `valid: false` with a `reason`. |
| `400` | `validation_error` | Missing or malformed `qr_code`. |
| `401` | `unauthorized` | Missing/expired Bearer token. |

---

## 4. `POST /v1/areas`

Creates the Area and **automatically generates** `AreaID` and one `CollectorID` QR (`FR-ADMIN-003`). Admin never submits Leader/Collector names (`OQ-002`).

### Request

```http
POST /v1/areas
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "rt_no": "04",
  "rw_no": "02",
  "kelurahan": "Melati",
  "kecamatan": "Sukamaju",
  "city": "Kota Bekasi"
}
```

### Response `201 Created`

```json
{
  "data": {
    "id": "a1000000-0000-4000-8000-000000000004",
    "rt_no": "04",
    "rw_no": "02",
    "kelurahan": "Melati",
    "kecamatan": "Sukamaju",
    "city": "Kota Bekasi",
    "area_qr": "area:b1000000-0000-4000-8000-000000000004",
    "collector_qrs": [
      "collector:c1000000-0000-4000-8000-000000000004"
    ],
    "is_active": true,
    "created_at": "2026-12-10T08:15:00+07:00"
  }
}
```

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `rt_no` | string | yes | Trimmed, non-empty. |
| `rw_no` | string | yes | Trimmed, non-empty. |
| `kelurahan` | string | yes | Trimmed, non-empty. |
| `kecamatan` | string | yes | Trimmed, non-empty. |
| `city` | string | yes | Trimmed, non-empty. |

- The tuple `(rt_no, rw_no, kelurahan, kecamatan, city)` must be unique among non-deleted Areas → `409 conflict`.
- `area_qr` and `collector_qrs` are server-generated UUID v4; client-supplied values are ignored.
- MVP issues exactly **one** CollectorID per Area; the array shape is kept for multi-collector support.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Any required field empty: `Lengkapi data area.` with `details` per field. |
| `409` | `conflict` | Duplicate RT address. |

---

## 5. `PATCH /v1/areas/{id}`

Partial update. Omitted fields are unchanged.

### Request

```json
{
  "kelurahan": "Melati Barat",
  "is_active": false
}
```

### Response `200 OK`

Full Area object (as §2).

### Rules & validation

| Field | Type | Rule |
| :--- | :--- | :--- |
| `rt_no`, `rw_no`, `kelurahan`, `kecamatan`, `city` | string | If provided, trimmed and non-empty. |
| `is_active` | boolean | Deactivating hides the Area from active lists but keeps history. |

- Same uniqueness rule as create. `area_qr` / `collector_qrs` are not editable here — use §7.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Empty string supplied for a required field. |
| `404` | `not_found` | Area unknown. |
| `409` | `conflict` | Result duplicates another Area. |

---

## 6. `DELETE /v1/areas/{id}`

Soft-delete. The Area and its QRs disappear from all list/lookup responses.

```http
DELETE /v1/areas/a1000000-0000-4000-8000-000000000004
Authorization: Bearer <access_token>
```

### Response `204 No Content`

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `404` | `not_found` | Area unknown/already deleted. |
| `409` | `conflict` | Area still has active leaders, residents, or other referenced data. Reassign/deactivate first. |

---

## 7. `POST /v1/areas/{id}/qr/regenerate`

Issues a new `AreaID` UUID and a new `CollectorID` UUID. Old QR strings stop resolving immediately.

```http
POST /v1/areas/a1000000-0000-4000-8000-000000000003/qr/regenerate
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": {
    "id": "a1000000-0000-4000-8000-000000000003",
    "rt_no": "03",
    "rw_no": "02",
    "kelurahan": "Melati",
    "kecamatan": "Sukamaju",
    "city": "Kota Bekasi",
    "area_qr": "area:b1000000-0000-4000-8000-000000000099",
    "collector_qrs": [
      "collector:c1000000-0000-4000-8000-000000000099"
    ],
    "is_active": true,
    "created_at": "2026-12-01T07:00:00+07:00"
  }
}
```

### Rules & validation

- No request body.
- Regeneration invalidates the **old** QR for both leader sign-in and collector sign-in; the mobile apps must be told to rescan.
- Repeating the action is allowed and always produces a new pair (not idempotent by design; use `Idempotency-Key` if a retrying client needs stability).

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `404` | `not_found` | Area unknown. |
