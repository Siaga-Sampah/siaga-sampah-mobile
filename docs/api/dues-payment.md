# API Contract — Sanitation Dues (`/v1/dues-payments`)

> Shared conventions: [README.md](README.md). Cash-only monthly dues (`OQ-005`, `FR-LEADER-004`, `FR-RESIDENT-003`, `FR-RESIDENT-004`).  
> Domain source: `DuesRepository`, `DuesPayment`, `PaymentStatus`, `PaymentMethod`, `PaymentReceipt` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/dues-payments` | Area dues by period/status | admin, leader |
| `GET` | `/v1/dues-payments/mine` | Caller's payment history | resident |
| `GET` | `/v1/dues-payments/pending` | Awaiting Leader confirmation | leader |
| `GET` | `/v1/dues-payments/by-token` | Resolve a cash token | leader |
| `POST` | `/v1/dues-payments` | Submit cash payment (upsert per period) | resident |
| `POST` | `/v1/dues-payments/{id}/confirm` | `pending_confirmation` → `paid` | leader |
| `POST` | `/v1/dues-payments/{id}/reject` | `pending_confirmation` → `rejected` | leader |
| `GET` | `/v1/dues-payments/{id}/receipt` | Downloadable receipt data | resident, leader |

---

## Dues payment object

```json
{
  "id": "40000000-0000-4000-8000-000000000001",
  "area_id": "a1000000-0000-4000-8000-000000000003",
  "resident_id": "30000000-0000-4000-8000-000000000001",
  "resident_name": "Budi Santoso",
  "period": "2026-12",
  "amount": 25000,
  "method": "cash",
  "status": "paid",
  "token": "TUN-2612-001",
  "paid_at": "2026-12-10T09:00:00+07:00",
  "confirmed_at": "2026-12-10T10:00:00+07:00",
  "rejection_reason": null
}
```

- `period`: `YYYY-MM` (maps to `MonthYear`). `amount` is whole Rupiah.
- `status`: `unpaid` | `pending_confirmation` | `paid` | `rejected`.
- `method`: `cash` | `bank_transfer` | `qris` — **only `cash` is active in MVP**.
- `token`: `TUN-YYMM-NNN`, unique per period, shown to the Resident and checked by the Leader.

---

## 1. `GET /v1/dues-payments`

Leader's `Iuran` screen: status/month/year filters.

```http
GET /v1/dues-payments?area_id=a1000000-0000-4000-8000-000000000003&period=2026-12&status=paid&page=1&per_page=20
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `area_id` | UUID | Required for leader; must match token `area_id`. |
| `period` | `YYYY-MM` | Optional; replaces separate month/year filters. |
| `status` | enum | Optional single status. |
| `page`, `per_page` | integer | Pagination, defaults `1` / `20`. |

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "40000000-0000-4000-8000-000000000001",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "resident_id": "30000000-0000-4000-8000-000000000001",
      "resident_name": "Budi Santoso",
      "period": "2026-12",
      "amount": 25000,
      "method": "cash",
      "status": "paid",
      "token": "TUN-2612-001",
      "paid_at": "2026-12-10T09:00:00+07:00",
      "confirmed_at": "2026-12-10T10:00:00+07:00",
      "rejection_reason": null
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 5, "total_pages": 1 }
}
```

Sorted by `resident_name` ascending.

---

## 2. `GET /v1/dues-payments/mine`

Resident's `History Pembayaran` with year filter. Caller comes from the token.

```http
GET /v1/dues-payments/mine?year=2026&page=1&per_page=20
Authorization: Bearer <access_token>
```

| Query param | Type | Rule |
| :--- | :--- | :--- |
| `year` | integer | Optional, e.g. `2026`. |
| `period` | `YYYY-MM` | Optional; narrower than `year`. |
| `page`, `per_page` | integer | Pagination, defaults `1` / `20`. |

### Response `200 OK`

Same object shape as §1, sorted by `period` descending. `status: "unpaid"` rows may be included so the `Pembayaran` tab can show the current month's bill.

---

## 3. `GET /v1/dues-payments/pending`

Leader dashboard's `Perlu konfirmasi` list.

```http
GET /v1/dues-payments/pending?area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": [
    {
      "id": "40000000-0000-4000-8000-000000000002",
      "resident_name": "Siti Aminah",
      "period": "2026-12",
      "amount": 25000,
      "method": "cash",
      "status": "pending_confirmation",
      "token": "TUN-2612-002",
      "paid_at": "2026-12-10T09:20:00+07:00"
    }
  ],
  "meta": { "page": 1, "per_page": 20, "total": 1, "total_pages": 1 }
}
```

---

## 4. `GET /v1/dues-payments/by-token`

Leader verifies the token shown by the Resident.

```http
GET /v1/dues-payments/by-token?token=TUN-2612-002
Authorization: Bearer <access_token>
```

### Response `200 OK`

Single dues object. Matching is case-sensitive after trim; the token must belong to the Leader's Area, else `404 not_found` (do not leak other Areas' tokens).

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Missing/blank `token`. |
| `404` | `not_found` | Token unknown or outside the Leader's Area. |

---

## 5. `POST /v1/dues-payments`

Resident submits cash payment for a period. This is an **upsert** keyed by `(resident_id, period)`: a new row starts at `unpaid`; re-submitting an `unpaid`/`rejected` row reuses it and assigns a **new** token.

### Request

```http
POST /v1/dues-payments
Authorization: Bearer <access_token>
Content-Type: application/json
Idempotency-Key: 7d3a9f10-2b5c-4e68-a091-c2d3e4f5a6b7
```

```json
{
  "period": "2026-12",
  "amount": 25000
}
```

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `period` | `YYYY-MM` | yes | Must be a valid month `01..12`. |
| `amount` | integer | yes | Must be `> 0` (`Nominal harus lebih dari 0.`). |

- `resident_id`, `area_id`, `resident_name` come from the token; client values are ignored.
- `method` is forced to `cash`. Sending `bank_transfer` or `qris` returns `400 validation_error` in MVP (`OQ-005`) — the UI shows those options disabled.
- If the existing row is `paid` or `pending_confirmation` → `409 conflict` (`Pembayaran periode ini sudah diproses.`).
- Initial status is `pending_confirmation`; `paid_at` is set server-side; `confirmed_at` is `null`.
- Return `201 Created` for a new row, `200 OK` when reusing an existing `unpaid`/`rejected` row.

### Response `201 Created`

```json
{
  "data": {
    "id": "40000000-0000-4000-8000-000000000002",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "resident_id": "30000000-0000-4000-8000-000000000001",
    "resident_name": "Budi Santoso",
    "period": "2026-12",
    "amount": 25000,
    "method": "cash",
    "status": "pending_confirmation",
    "token": "TUN-2612-003",
    "paid_at": "2026-12-10T11:05:00+07:00",
    "confirmed_at": null,
    "rejection_reason": null
  }
}
```

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Bad period, `amount <= 0`, or non-cash method. |
| `403` | `permission_denied` | Resident not bound to an Area / incomplete profile. |
| `404` | `not_found` | Resident account missing. |
| `409` | `conflict` | Period already `paid` or `pending_confirmation`. |

---

## 6. `POST /v1/dues-payments/{id}/confirm`

Leader `Konfirmasi Lunas`. No request body.

```http
POST /v1/dues-payments/40000000-0000-4000-8000-000000000002/confirm
Authorization: Bearer <access_token>
```

### Response `200 OK`

Dues object with `status: "paid"`, `confirmed_at` set to now. `paid_at` is preserved.

### Rules & validation

- Source status must be `pending_confirmation`, else `409 conflict` (`Pembayaran tidak menunggu konfirmasi.`).
- Payment must belong to the Leader's Area, else `403 permission_denied`.
- Confirming makes the payment eligible for `GET /v1/dues-payments/{id}/receipt` and for the Leader's deposit recap.

---

## 7. `POST /v1/dues-payments/{id}/reject`

Leader `Tolak`.

### Request

```json
{ "reason": "Uang tidak sesuai nominal." }
```

`reason` optional; empty becomes `null`.

### Response `200 OK`

Dues object with `status: "rejected"` and `rejection_reason` set.

### Rules & validation

- Source status must be `pending_confirmation`, else `409 conflict`.
- The Resident may re-submit the same period afterwards (§5) because a `rejected` row is reusable.

---

## 8. `GET /v1/dues-payments/{id}/receipt`

Data behind `Detail Pembayaran` / `Download Struk Pembayaran` (`RES-06`). The app renders the PDF/image locally from these fields.

```http
GET /v1/dues-payments/40000000-0000-4000-8000-000000000001/receipt
Authorization: Bearer <access_token>
```

### Response `200 OK`

```json
{
  "data": {
    "transaction_id": "40000000-0000-4000-8000-000000000001",
    "resident_name": "Budi Santoso",
    "period_label": "Desember 2026",
    "amount": 25000,
    "method": "cash",
    "paid_at": "2026-12-10T09:00:00+07:00"
  }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `403` | `permission_denied` | Caller is not the owning Resident nor a Leader of that Area. |
| `404` | `not_found` | Payment unknown. |
| `409` | `conflict` | Payment is not `paid` yet. |

---

## 9. State machine

```mermaid
stateDiagram-v2
    [*] --> unpaid: period starts
    unpaid --> pending_confirmation: resident submits cash + token
    pending_confirmation --> paid: leader confirm
    pending_confirmation --> rejected: leader reject
    rejected --> pending_confirmation: resident re-submit (new token)
    paid --> [*]
```

> One record per `(resident_id, period)` — enforced by a unique constraint in `docs/database/erd.md`.
