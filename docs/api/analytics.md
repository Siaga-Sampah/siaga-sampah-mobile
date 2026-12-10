# API Contract — Analytics (`/v1/analytics`)

> Shared conventions: [README.md](README.md). Operational & financial analytics (`FR-ADMIN-004`, `FR-LEADER-006`, `FR-COLLECTOR-005`, `OQ-013`).  
> Domain source: `AnalyticsRepository`, `AnalyticsSnapshot`, `MonthlyTrendPoint`, `AreaAnalyticsSummary` in `packages/shared`.

## Endpoints

| Method | Path | Description | Roles |
| :--- | :--- | :--- | :--- |
| `GET` | `/v1/analytics` | Unified monthly snapshot, scoped by role | admin, leader, collector |

One endpoint serves all three analytic screens. Authorization (not a role-specific path) determines the scope, matching the three `AnalyticsRepository` methods on the backend.

---

## 1. `GET /v1/analytics`

### Request (Admin — cross-RT)

```http
GET /v1/analytics?period=2026-12
Authorization: Bearer <access_token>
```

### Request (Leader / Collector — own Area)

```http
GET /v1/analytics?period=2026-12&area_id=a1000000-0000-4000-8000-000000000003
Authorization: Bearer <access_token>
```

| Query param | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `period` | `YYYY-MM` | yes | `month` must be `01..12`. Invalid → `400 validation_error`. |
| `area_id` | UUID | for leader/collector | Must equal the token's `area_id`, otherwise `403 permission_denied`. Admin may omit it (all RTs) or pass one to drill down. |

### Response `200 OK`

```json
{
  "data": {
    "period": "2026-12",
    "resident_count": 5,
    "paid_households": 3,
    "unpaid_households": 2,
    "dues_collected": 75000,
    "dues_target": 125000,
    "routine_pickups": 18,
    "extra_pickups": 4,
    "volume_m3": 4.28,
    "organic_m3": 1.92,
    "inorganic_m3": 0.45,
    "mixed_m3": 1.91,
    "deposit_total": 1150000,
    "predicted_volume_m3": 4.6,
    "trend": [
      {
        "period": "2026-10",
        "pickup_count": 16,
        "volume_m3": 3.8,
        "dues_collected": 110000
      },
      {
        "period": "2026-11",
        "pickup_count": 20,
        "volume_m3": 4.1,
        "dues_collected": 125000
      }
    ],
    "area_breakdown": [
      {
        "area_id": "a1000000-0000-4000-8000-000000000003",
        "rt_label": "RT 03",
        "resident_count": 5,
        "paid_households": 3,
        "dues_collected": 75000,
        "dues_target": 125000,
        "pickup_count": 22,
        "volume_m3": 4.28
      }
    ]
  }
}
```

### Field meaning & derivation

| Field | Type | Derivation (MVP) |
| :--- | :--- | :--- |
| `period` | `YYYY-MM` | Mirrors the request. |
| `resident_count` | integer | Count of non-deleted `user_residents` in scope. |
| `paid_households` | integer | `dues_payments` with `status = paid` for the period. |
| `unpaid_households` | integer | Residents without a `paid` payment for the period. |
| `dues_collected` | integer | Sum of `amount` for `paid` payments in the period. |
| `dues_target` | integer | `resident_count × 25000` (`MockDataSource.monthlyDuesAmount`). |
| `routine_pickups` | integer | Completed `collection_scans` in the period. |
| `extra_pickups` | integer | `pickup_requests` with `status = completed` in the period. |
| `volume_m3` | number | Sum of `volume_liters / 1000` over completed scans. |
| `organic_m3`, `inorganic_m3`, `mixed_m3` | number | `volume_m3` grouped by `dominant_category`. |
| `deposit_total` | integer | Sum of `nominal` for `confirmed` handovers in the period. |
| `predicted_volume_m3` | number \| null | Optional next-month estimate; **mock value in MVP** (`OQ-013`). |
| `trend[]` | array | Up to 12 monthly points (`period`, `pickup_count`, `volume_m3`, `dues_collected`). |
| `area_breakdown[]` | array | Cross-RT rows; **empty for leader/collector**. |

### Rules & validation

- Data is read-only; no client-supplied aggregates are accepted.
- `area_breakdown` is populated only for Admin. Leader/Collector always receive `[]` (never another Area's figures).
- Money fields are integers; volume fields are numbers in cubic meters with up to 3 decimals.
- `period` filters by calendar month in `+07:00` (WIB), consistent with all other endpoints.
- Soft-deleted rows are excluded from every aggregate.
- Known empty state: if no data exists for the period, all counters are `0`, `trend` and `area_breakdown` are `[]`, `predicted_volume_m3` is `null` — **not** an error.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Missing/invalid `period`. |
| `401` | `unauthorized` | Missing/expired token. |
| `403` | `permission_denied` | Leader/collector requested an Area other than their own, or resident role used the endpoint. |
