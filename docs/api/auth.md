# API Contract — Authentication & Profile (`/v1/auth`)

> Shared conventions: [README.md](README.md). Roles: [permission matrix](README.md#6-roles--permissions-summary).  
> Domain source: `AuthRepository`, `UserProfile`, `Role`, `QrPayload` in `packages/shared` / `packages/core`.

## Endpoints

| Method | Path | Description | Auth | Roles |
| :--- | :--- | :--- | :--- | :--- |
| `POST` | `/v1/auth/admin/login` | Username/email/phone + password login | Public | — |
| `POST` | `/v1/auth/qr/login` | QR sign-in for Leader, Collector, Resident | Public | — |
| `GET` | `/v1/auth/me` | Current signed-in user | Bearer | all |
| `PATCH` | `/v1/auth/me` | Update own profile (name, address, family count) | Bearer | all |
| `POST` | `/v1/auth/logout` | Revoke the current access token | Bearer | all |

---

## 1. `POST /v1/auth/admin/login`

Authenticates the Administrator. MVP credentials are `admin` / `admin` (`FR-AUTH-001`). The `username` field also accepts the admin's `email` or `phone` if those are populated.

### Request

```http
POST /v1/auth/admin/login
Content-Type: application/json
```

```json
{
  "username": "admin",
  "password": "admin"
}
```

### Response `200 OK`

```json
{
  "data": {
    "user": {
      "id": "20000000-0000-4000-8000-000000000000",
      "role": "admin",
      "name": "Super Admin",
      "area_id": null,
      "address": null,
      "family_count": 0,
      "profile_complete": true
    },
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400
  }
}
```

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `username` | string | yes | Trimmed; must not be empty. May be username, email, or phone. |
| `password` | string | yes | Must not be empty. Compared against `password_hash`; never returned in JSON. |

- A QR login with `role: "admin"` is rejected — Admin must use this endpoint.
- Passwords must be hashed at rest (bcrypt/Argon2); plaintext is forbidden.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | `username` or `password` empty. |
| `401` | `auth_error` | Wrong credentials. Message: `Username atau password salah.` |
| `404` | `not_found` | Admin account missing. |

---

## 2. `POST /v1/auth/qr/login`

Scans a QR payload and binds the session to its Area. QR format is `<type>:<uuid>` (`QrPayload`).

### Request

```http
POST /v1/auth/qr/login
Content-Type: application/json
```

```json
{
  "qr_code": "area:b1000000-0000-4000-8000-000000000003",
  "role": "leader"
}
```

Other examples:

```json
{ "qr_code": "collector:c1000000-0000-4000-8000-000000000003", "role": "collector" }
```

```json
{ "qr_code": "resident:d1000000-0000-4000-8000-000000000009", "role": "resident" }
```

### Response `200 OK`

```json
{
  "data": {
    "user": {
      "id": "20000000-0000-4000-8000-000000000001",
      "role": "leader",
      "name": "Hendra Wijaya",
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "address": null,
      "family_count": 0,
      "profile_complete": true
    },
    "is_new_user": false,
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400
  }
}
```

First-time Resident (unassigned `ResidentID` from the Leader's pool) returns the same shape with `is_new_user: true` and an incomplete profile that **must** be completed via `PATCH /v1/auth/me` before other endpoints are usable:

```json
{
  "data": {
    "user": {
      "id": "d1000000-0000-4000-8000-000000000009",
      "role": "resident",
      "name": null,
      "area_id": "a1000000-0000-4000-8000-000000000003",
      "address": null,
      "family_count": 0,
      "profile_complete": false
    },
    "is_new_user": true,
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": 86400
  }
}
```

### Rules & validation

| `role` | Required QR type | Behavior |
| :--- | :--- | :--- |
| `leader` | `area` | Looks up Area by `area_id` QR; binds the existing Leader account of that Area. |
| `collector` | `collector` | Looks up Area by `collector` QR; binds that Area's Collector account. |
| `resident` | `resident` | Matches an existing resident, **or** consumes an unassigned QR and creates an incomplete resident profile. |
| `admin` | — | Rejected with `401 auth_error`; use `/auth/admin/login`. |

- `qr_code` must match `^(area|collector|resident|operation):[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$`.
- The QR type prefix must match `role`; a mismatch is `401 auth_error` (e.g. `QR bukan AreaID Ketua RT.`).
- An unassigned ResidentID QR is single-use: after a successful first login it is removed from the pool and cannot onboard a second user.
- `profile_complete` is `true` only when both `name` and `address` are non-empty. The mobile router redirects incomplete residents to `Lengkapi Profil`.
- For incomplete residents, all endpoints except `/auth/me`, `/auth/logout`, and `PATCH /auth/me` return `403 permission_denied`.

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | Malformed QR payload. `Kode QR tidak valid.` |
| `401` | `auth_error` | Wrong QR type for the role, or `role: "admin"`. |
| `403` | `permission_denied` | Profile incomplete (for non-profile endpoints). |
| `404` | `not_found` | QR/Area/account unknown (`QR warga tidak dikenali.`, `Area tidak ditemukan.`). |

---

## 3. `GET /v1/auth/me`

Returns the user resolved from the Bearer token. No ID is accepted in the request.

### Response `200 OK`

```json
{
  "data": {
    "id": "30000000-0000-4000-8000-000000000001",
    "role": "resident",
    "name": "Budi Santoso",
    "area_id": "a1000000-0000-4000-8000-000000000003",
    "address": "Blok A2 No. 05",
    "family_count": 4,
    "profile_complete": true
  }
}
```

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `401` | `unauthorized` | Missing/expired token. |
| `404` | `not_found` | Token references a deleted user. |

---

## 4. `PATCH /v1/auth/me`

Updates the caller's own profile. Omitted fields are unchanged; explicit `null` clears a value. Used by all roles for the simple `Profil` screen (`OQ-007`) and by the Resident's first-login form (`RES-02`).

### Request

```http
PATCH /v1/auth/me
Authorization: Bearer <access_token>
Content-Type: application/json
```

```json
{
  "name": "Budi Santoso",
  "address": "Blok A2 No. 05",
  "family_count": 4
}
```

### Response `200 OK`

Same user object as `GET /v1/auth/me` (with updated values).

### Rules & validation

| Field | Type | Required | Rule |
| :--- | :--- | :---: | :--- |
| `name` | string \| null | no | Trimmed. Required to reach `profile_complete` for Resident/Leader/Collector. |
| `address` | string \| null | no | Trimmed, e.g. `Blok A2 No. 05`. Resident only in practice. |
| `family_count` | integer \| null | no | If provided, must be `>= 1`. |

- `family_count` is editable by the Leader on `Data Warga` too (see [resident.md](resident.md)), but here a user may only edit their own.
- Attempting to change `role`, `area_id`, or `id` is ignored (unknown/read-only fields).

### Errors

| HTTP | Code | Condition |
| :--- | :--- | :--- |
| `400` | `validation_error` | `family_count < 1`, or empty body. |
| `401` | `unauthorized` | Missing/expired token. |

---

## 5. `POST /v1/auth/logout`

Revokes the presented token. The client must also clear local storage.

### Request

```http
POST /v1/auth/logout
Authorization: Bearer <access_token>
```

### Response `204 No Content`

No body. Repeating logout with an already-revoked token is idempotent and also returns `204`.

---

## 6. User object reference

| Field | Type | Notes |
| :--- | :--- | :--- |
| `id` | string (UUID) | PK of `users`. |
| `role` | string (enum) | `admin`, `leader`, `resident`, `collector`. |
| `name` | string \| null | `null` until set. |
| `area_id` | string (UUID) \| null | `null` for Admin; bound by QR login for other roles. |
| `address` | string \| null | Resident block/address. |
| `family_count` | integer | Number of family members; `0` until set. |
| `profile_complete` | boolean | Derived: `name` and `address` both non-empty. |

> `area_id` here is the Area **primary key** (`areas.id`), not the `area:` QR UUID. The QR UUID is only used in `qr_code` payloads and `GET /v1/areas/validate`.
