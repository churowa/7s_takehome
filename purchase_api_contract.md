# Purchase API Contract

This contract proposes the production boundary needed to replace Food Mart's temporary local
purchase client. It keeps payment collection outside the current take-home scope while providing a
reliable way to submit grouped cart quantities exactly once.

## Endpoint

`POST /v1/purchases`

Required headers:

```http
Authorization: Bearer <access-token>
Content-Type: application/json
Idempotency-Key: <client-generated-uuid>
```

The app generates a new idempotency key when the user starts a purchase and reuses that key when
retrying the same uncertain request. A user-initiated purchase of a changed cart uses a new key.

## Request

```json
{
  "items": [
    {
      "item_id": "a1f7b3e5-4c1d-42e9-8f2a-8cbb8b1f6f01",
      "quantity": 2
    },
    {
      "item_id": "b4c880a6-5e1c-4752-99b3-f3e3f1ca0b41",
      "quantity": 1
    }
  ],
  "currency": "USD"
}
```

Rules:

- `items` must contain at least one entry.
- Each `item_id` must be unique in the request.
- `quantity` must be a positive integer.
- The server resolves current authoritative prices; clients do not submit trusted totals.
- The server validates availability and completes the purchase atomically.

## Success

Return `201 Created` for the first completed request and the same stored response for later requests
using the same idempotency key and equivalent body.

```json
{
  "purchase_id": "550e8400-e29b-41d4-a716-446655440000",
  "status": "completed",
  "items": [
    {
      "item_id": "a1f7b3e5-4c1d-42e9-8f2a-8cbb8b1f6f01",
      "quantity": 2,
      "unit_price_minor": 149
    },
    {
      "item_id": "b4c880a6-5e1c-4752-99b3-f3e3f1ca0b41",
      "quantity": 1,
      "unit_price_minor": 399
    }
  ],
  "currency": "USD",
  "total_minor": 697,
  "completed_at": "2026-06-15T18:42:31Z"
}
```

Money is represented in integer minor units at the API boundary to avoid floating-point rounding.
The app clears only the quantities confirmed by a successful response.

## Actionable Failures

Failures use a consistent body:

```json
{
  "error": {
    "code": "item_unavailable",
    "message": "One or more items are unavailable.",
    "retryable": false,
    "details": [
      {
        "item_id": "a1f7b3e5-4c1d-42e9-8f2a-8cbb8b1f6f01",
        "code": "insufficient_inventory",
        "available_quantity": 1
      }
    ]
  }
}
```

Recommended statuses and codes:

| HTTP status | Code | Client action |
|---|---|---|
| `400` | `invalid_request` | Correct malformed or invalid fields before retrying. |
| `401` | `authentication_required` | Refresh authentication, then retry with the same idempotency key. |
| `409` | `idempotency_conflict` | Stop retrying; the key was reused with a different request body. |
| `422` | `item_unavailable` | Preserve the cart and show affected items or available quantities. |
| `422` | `price_changed` | Preserve the cart and require confirmation of authoritative prices. |
| `429` | `rate_limited` | Preserve the cart and retry after `Retry-After`. |
| `500`, `502`, `503`, `504` | `service_unavailable` | Preserve the cart and allow retry with the same idempotency key. |

Transport failures and timeouts have an uncertain outcome. The client must preserve the cart and
retry with the same idempotency key so the server can return the original result without creating a
duplicate purchase.

## Idempotency Semantics

- The server atomically reserves the idempotency key before processing the purchase.
- Equivalent repeated requests return the original status and response body.
- Reusing a key with a different body returns `409 idempotency_conflict`.
- Keys should remain valid for at least 24 hours.
- Concurrent requests using the same key must resolve to one purchase.

## Take-Home Client Behavior

The app uses an injected value-type `PurchaseClient`. Its live placeholder succeeds only in
`DEBUG` builds so the simulator flow can be demonstrated without an endpoint. Non-debug builds
return an unavailable failure, preserve the cart, and expose the retry path.
