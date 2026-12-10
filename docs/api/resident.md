# API Contract — Resident Onboarding (`/v1/residents`)

> Shared conventions: [README.md](README.md). Leader-managed within its own Area (`FR-LEADER-002`, `OQ-012`).  
> Domain source: `ResidentRepository`, `UserProfile` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/residents` | Registered residents of an Area | leader |
| `GET` | `/v1/residents/{id}` | Resident detail | leader |
| `POST` | `/v1/resident-qr-codes` | Generate an unassigned `ResidentID` QR | leader |
| `GET` | `/v1/resident-qr-codes` | List issued, unused QR codes | leader |
| `PATCH` | `/v1/residents/{id}` | Edit `name`, `family_count`, `address` | leader |
| `DELETE` | `/v1/residents/{id}` | Soft-delete resident | leader |

> A Resident reads/updates **their own** profile via `GET/PATCH /v1/auth/me` ([auth.md](auth.md)) — there is no resident-scoped route under `/v1/residents`.

---

## 1. `GET /v1/residents`

### Request

```http
GET /v1/residents?area_id=a1000000-0000-4000-8000-000000000003&page=1&per_page=20&search=Siti
Authorization: Bearer <access_token>
```

| Query param | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `area_id` | UUID | yes | Must equal the Leader's token `area_id`; otherwise `403 permission_denied`. |
| `page`, `per_page` | integer | no | Pagination, defaults `1` / `20`. |
| `search` | string | no | Case-insensitive match on `name` / `address`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "30000000-0000-4000-8000-000000000001",
      "role": "resident",
      "name": "Budi Santoso",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "address": "Blok A2 No. 05",
      "family_count": 4,
      "profile_complete": true
    },
    {
      "id": "30000000-0000-4000-8000-000000000002",
      "role": "resident",
      "name": "Siti Aminah",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "address": "Blok B1 No. 12",
      "family_count": 3,
      "profile_complete": true
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 5, "total_pages": 1 }
}
```

Sorted by `name` ascending (matching `MockDataSource.residentsIn`).

---

## 2. `GET /v1/residents/{id}`

```http
GET /v1/residents/30000000-0000-4000-8000-000000000001
Authorization: Bearer <access_token>
```

### Response `200 OK`

Single resident object (same shape as §1).

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `403` | `permission_denied` | Resident belongs to another Area. |
| `404` | `not_found` | ID unknown, deleted, or not a resident. |

---

## 3. `POST /v1/resident-qr-codes`

Generates a new **unassigned** `ResidentID`. No name or address is entered at this step (`OQ-002`). The Leader prints/shares the QR offline; a Resident consumes it through `POST /v1/auth/qr/login`.

### Request

```http
POST /v1/resident-qr-codes
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "area_id": "a1000000-0000-4000-8000-000000000003"
}
```

### Response `201 Created`

```json
{
  "data": {
    "qr_code": "resident:d1000000-0000-4000-8000-000000000009",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "is_used": false,
    "created_at": "2026-12-10T09:05:00+07:00"
  }
}
```

### Rules & validation

- `area_id` is required and must be the Leader's own Area, else `403 permission_denied`; unknown Area → `404 not_found`.
- The generated UUID is unique across all QR codes and stored in `resident_qrs`.
- Each QR can onboard exactly one Resident; after first login it is marked `is_used: true` and no longer returned by §4.
- This action is not idempotent — each call issues a new QR. Use `Idempotency-Key` for retrying clients.

---

## 4. `GET /v1/resident-qr-codes`

Lists QR codes issued for an Area, optionally only the unused ones.

```http
GET /v1/resident-qr-codes?area_id=a1000000-0000-4000-8000-000000000003&unused=true
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `area_id` | UUID | Required; must be the Leader's own Area. |
| `unused` | boolean | `true` → only `is_used = false`. Default `false` (all). |

### Response `200 OK`

```json
{
  "data": [
    {
      "qr_code": "resident:d1000000-0000-4000-8000-000000000008",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "is_used": false,
      "created_at": "2026-12-09T14:20:00+07:00"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 1, "total_pages": 1 }
}
```

---

## 5. `PATCH /v1/residents/{id}`

Edits only the three fields allowed on Leader's `Data Warga` (`OQ-012`): **Nama**, **Jumlah Keluarga**, **Alamat**. No `NIK KK`, `No HP`, or `Jenis Role` in MVP.

### Request

```http
PATCH /v1/residents/30000000-0000-4000-8000-000000000001
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "name": "Budi Santoso",
  "family_count": 5,
  "address": "Blok A2 No. 05"
}
```

### Response `200 OK`

Updated resident object (same shape as §1).

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `name` | string \| null | no | Trimmed. |
| `address` | string \| null | no | Trimmed. |
| `family_count` | integer \| null | no | If provided, must be `>= 1` → `Jumlah keluarga minimal 1.` |

- Omitted fields are unchanged; `null` clears the value.
- Read-only fields (`id`, `role`, `area_id`) are ignored.
- Hidden fields (`nik_kk`, `phone`) must not be accepted or returned in MVP.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | `family_count < 1`. |
| `403` | `permission_denied` | Resident outside the Leader's Area. |
| `404` | `not_found` | Unknown resident. |

---

## 6. `DELETE /v1/residents/{id}`

Soft-deletes the resident.

```http
DELETE /v1/residents/30000000-0000-4000-8000-000000000001
Authorization: Bearer <access_token>
```

### Response `204 No Content`

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `403` | `permission_denied` | Resident outside the Leader's Area. |
| `404` | `not_found` | Unknown resident. |
| `409` | `conflict` | Resident still referenced by pickup requests, dues, or an active handover — resolve those first. |

---

## 7. Onboarding sequence (cross-feature)

```mermaid
sequenceDiagram
    participant L as Leader
    participant API as API
    participant R as Resident
    L->>API: POST /v1/resident-qr-codes {area_id}
    API-->>L: 201 {qr_code: "resident:<uuid>"}
    L->>R: share QR offline
    R->>API: POST /v1/auth/qr/login {qr_code, role:"resident"}
    API-->>R: 200 {user.profile_complete:false, access_token}
    R->>API: PATCH /v1/auth/me {name, address}
    API-->>R: 200 {profile_complete:true}
    L->>API: GET /v1/residents?area_id=...
    API-->>L: 200 resident now listed
```
