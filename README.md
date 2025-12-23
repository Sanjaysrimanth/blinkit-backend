# Blinkit Clone – Backend Architecture (Supabase + APISIX)

This repository contains the backend infrastructure for a Blinkit-style ordering system.

It demonstrates:
- Secure JWT-based authentication
- Order creation & lifecycle management
- Row Level Security (RLS) with Supabase
- API Gateway routing using Apache APISIX
- Clean separation of user, admin, and internal APIs

---

## 🧱 Architecture Overview

Client (Frontend / curl / mobile)
|
| Authorization: Bearer <JWT>
v
APISIX (API Gateway)
|
| Routed + rewritten requests
v
Supabase
├── Auth (JWT)
├── Edge Functions (business logic)
└── Postgres (RLS enabled)

markdown
Copy code

- **JWTs** are issued by Supabase Auth
- **APISIX** routes requests by resource
- **Supabase Edge Functions** handle writes
- **Supabase REST (PostgREST)** handles reads
- **RLS** enforces per-user access

---

## 📁 Project Structure

blinkitclone/
├── supabase/
│ ├── functions/
│ │ ├── create-order/
│ │ └── update-order-status/
│ └── migrations/
│
├── scripts/
│ ├── get-jwt.sh
│ ├── dev-call-create-order.sh
│ ├── dev-get-my-orders.sh
│ ├── dev-get-order-details.sh
│ └── apisix/
│ ├── 01-orders-list.sh
│ ├── 02-order-details.sh
│ ├── 03-order-history.sh
│ └── setup-orders-routes.sh
│
├── .env.example
├── .env.local # NOT COMMITTED
├── .gitignore
└── README.md

yaml
Copy code

---

## 🔐 Environment Configuration

### `.env.example` (Committed)

Contains placeholders only.  
Used by teammates to know what to configure.

### `.env.local` (DO NOT COMMIT)

Contains:
- Supabase URL
- Supabase anon key
- Dev email/password
- APISIX admin key

```bash
source .env.local
🚨 What MUST be changed before pushing to GitHub
❌ NEVER commit:

Supabase anon key

Supabase service role key

User email / password

APISIX admin key

JWTs

.env.local

✅ Safe to commit:

.env.example

All scripts using env variables

README

🔑 Authentication Flow
User logs in (email + password)

Supabase Auth returns a JWT

Client sends:

makefile
Copy code
Authorization: Bearer <JWT>
APISIX forwards JWT to Supabase

RLS enforces access automatically

📌 Frontend will generate JWTs — backend never stores passwords

📦 API Endpoints (via APISIX)
Create Order
bash
Copy code
POST /api/orders
→ Supabase Edge Function (create-order)

List My Orders
bash
Copy code
GET /api/orders
→ Supabase REST (user_orders_view)

Order Details
bash
Copy code
GET /api/orders/{order_id}
→ Supabase REST (order_details_view)

Order History
bash
Copy code
GET /api/orders/{order_id}/history
→ Supabase REST (order_status_history)

🧪 Local Development (Quick Start)
1️⃣ Requirements
Docker + Docker Compose

Supabase CLI

curl

jq

2️⃣ Start APISIX
bash
Copy code
docker compose up -d
3️⃣ Load environment
bash
Copy code
source .env.local
4️⃣ Install APISIX routes
bash
Copy code
./scripts/apisix/setup-orders-routes.sh
5️⃣ Create an order
bash
Copy code
./scripts/dev-call-create-order.sh
6️⃣ List orders
bash
Copy code
./scripts/dev-get-my-orders.sh
7️⃣ Get order details
bash
Copy code
./scripts/dev-get-order-details.sh <ORDER_ID>
🔄 Order Lifecycle
nginx
Copy code
created → paid → preparing → out_for_delivery → delivered
Transitions are validated server-side

History is automatically stored

RLS prevents cross-user access

🧠 Design Decisions
Writes → Edge Functions (logic + validation)

Reads → PostgREST views (fast + simple)

APISIX isolates public API surface

JWT-only auth (no session state)

MongoDB planned for menu/catalog service

🚧 Planned Next Steps
MongoDB integration for menu items

Admin & restaurant roles

Payment service integration

Webhook handling

Production deployment config

✅ Status
✔ Orders working
✔ JWT auth working
✔ APISIX routing working
✔ RLS enforced
✔ GitHub-safe structure

This repo is intentionally backend-only and API-first.

