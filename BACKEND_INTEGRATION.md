# Preliminary Express API contract

The paths, field names, and response shapes below match the Flutter integration points today. Finalize them with the backend team before implementing the Express routes. Paths are relative to `API_BASE_URL`, which may include a prefix such as `/api`.

## HTTP and authentication

- Requests with a body use `Content-Type: application/json`. Successful reads and mutations return the JSON object or array shown below. The logout and product-delete operations return `204 No Content`.
- Protected requests carry `Authorization: Bearer <token>`. Express derives the user ID and role from that session. Ownership checks apply to the customer's cart, addresses, and orders.
- Error responses use an HTTP status and a JSON body such as `{"message":"This item is out of stock.","code":"OUT_OF_STOCK"}`. The message can be displayed to the user and the code is optional. Use `401` for missing, invalid, or expired sessions and `403` for a signed-in user who lacks permission. Use `500` for unexpected server failures and return a generic message.
- IDs are server-issued and may arrive as strings or integers. Flutter normalizes them to strings for subsequent requests. Amounts can arrive as JSON numbers or MySQL decimal strings. The current UI displays US dollars.

## Shared response shapes

| Model | Fields |
| --- | --- |
| User | `id`, `name`, `email`, `role` (`customer` or `admin`), `address` (string or null) |
| Login response | `token` (bearer token), `user` (User) |
| Product | `id`, `title`, `subtitle`, `price`, `image` (absolute HTTP(S) URL, existing `images/...` asset path, or null) |
| Cart item | `product` (Product with the applicable unit price), `quantity` (integer) |
| Cart | `items` (CartItem array), `totalItems` (sum of quantities), `total` (authoritative cart amount) |
| Order item | `name` (saved product name), `quantity` (integer) |
| Order | `id`, `email` (customer), `items` (OrderItem array), `total` (authoritative order amount), `status`, `canCancel` (boolean provided by the server) |

The UI currently offers `Pending`, `Processing`, `Completed`, and `Cancelled` in the admin status control. The API validates status values and transitions. The customer UI uses the API's `canCancel` flag to show the cancellation button.

## Operations

| Purpose | Method and provisional path | Request fields | Success response | Access | Expected errors |
| --- | --- | --- | --- | --- | --- |
| Register a customer | `POST /auth/register` | `name`, `email`, `address`, `password` | `201` User | Public | `400/422` invalid fields or password policy, `409` duplicate email |
| Sign in | `POST /auth/login` | `email`, `password` | `200` Login response | Public | `400` missing fields, `401` invalid credentials, `429` throttled |
| Revoke the active session | `POST /auth/logout` | None | `204` | Customer or admin | `401` expired or invalid session |
| Browse and search the catalog | `GET /products` | Optional `search` query parameter | `200` Product array ordered for catalog display, possibly empty | Customer or admin | `400` invalid search |
| Create a product | `POST /admin/products` | `title`, `subtitle`, `price` | `201` Product with a server-issued ID | Admin | `400/422` invalid fields |
| Edit a product | `PATCH /admin/products/:id` | `title`, `subtitle`, `price` | `200` updated Product | Admin | `400/422` invalid fields, `404` unknown product |
| Delete a product | `DELETE /admin/products/:id` | None | `204` | Admin | `404` unknown product, `409` product cannot be deleted |
| Retrieve the customer's cart | `GET /cart` | None | `200` Cart, possibly empty | Customer | `401` invalid session |
| Add a product to the cart | `POST /cart/items` | `productId`, `quantity` to add | `200` updated Cart | Customer | `400/422` invalid quantity, `404` unknown product, `409` inventory conflict |
| Set the cart item quantity | `PUT /cart/items/:productId` | `quantity` | `200` updated Cart | Customer | `400/422` invalid quantity, `404` unknown item, `409` inventory conflict |
| Remove a cart item | `DELETE /cart/items/:productId` | None | `200` updated Cart | Customer | `404` unknown item |
| Clear the cart | `DELETE /cart` | None | `200` empty Cart with zero totals | Customer | `401` invalid session |
| Retrieve the customer's profile | `GET /me` | None | `200` User | Customer | `404` user profile unavailable |
| Save the customer's address | `PUT /me/address` | `address` | `200` updated User | Customer | `400/422` invalid address |
| Place a paid order | `POST /orders` | `paymentToken` from the payment provider | `201` confirmed Order | Customer | `402/422` payment declined or invalid token, `409` empty or changed cart, price or inventory conflict |
| Retrieve the customer's order history | `GET /orders` | None | `200` Order array, newest first | Customer | `401` invalid session |
| Cancel the customer's order | `POST /orders/:id/cancel` | None | `200` updated Order | Customer | `403/404` order unavailable to this user, `409` cancellation no longer allowed |
| Retrieve all orders | `GET /admin/orders` | None | `200` Order array, newest first | Admin | `403` insufficient permissions |
| Update an order status | `PATCH /admin/orders/:id/status` | `status` | `200` updated Order | Admin | `404` unknown order, `409` rejected transition, `422` unsupported status |

The product details screen uses the product returned in the catalog. The current admin form edits name, description, and price. When editing, Express should preserve the existing image field. The backend can return a null image for newly created products until image management is defined.

## Remaining integration work

- Implement the routes in Express and validate every request. Hash passwords on the server, enforce account uniqueness and permissions, and decide how tokens expire and are revoked. Keep database credentials in the server's environment.
- Connect Express to MySQL through `mysql2`. During development, use the local XAMPP MySQL setup and manage it with phpMyAdmin or DBeaver. For cloud deployment, configure Aiven and the Express runtime's database connection.
- Integrate the payment provider separately. The provider collects and tokenizes payment details. Flutter's order request sends the token alone. Express looks up the customer's cart and address, validates inventory and prices, verifies payment with the provider, and returns success only after the order and cart changes are committed. Decide how to identify retries and reconcile uncertain payment responses with the provider before enabling checkout.
- Agree on the contract in Postman, including JSON types, search behavior, roles, error responses, and failed payment cases. Set the deployed base URL and CORS configuration when the Express API is deployed to Vercel.
