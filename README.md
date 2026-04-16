# 🍱 ResQMeal — Food Waste Saver Platform

> **Rescue food. Save money. Save the planet.**

A production-grade 2-sided marketplace connecting food vendors with customers to reduce food waste through discounted surplus food deals.

---

## 📁 Project Structure

```
resqmeal/
├── backend/                  ← NestJS API (Node.js)
│   ├── db/migrations/
│   │   ├── 001_schema.sql    ← Run first (schema + triggers)
│   │   └── 002_seed.sql      ← Run second (dev seed data)
│   ├── src/modules/          ← auth, stores, listings, reservations,
│   │                            reviews, favorites, notifications,
│   │                            chat (WebSocket), analytics, users
│   ├── .env.example
│   └── package.json
│
├── customer_app/             ← Flutter Customer Mobile App
│   ├── lib/
│   │   ├── core/             ← api_client, models, theme, router
│   │   └── features/         ← auth, home, orders, profile,
│   │                            notifications, favorites, chat
│   ├── pubspec.yaml
│   └── lib/main.dart
│
├── vendor_app/               ← Flutter Vendor Mobile App
│   ├── lib/
│   │   ├── core/             ← api_client, models, theme, router
│   │   └── features/         ← auth, dashboard, listings, orders, profile
│   ├── pubspec.yaml
│   └── lib/main.dart
│
└── vendor_dashboard/         ← Next.js 14 Vendor Web Dashboard
    ├── src/app/
    │   ├── login/            ← Auth page
    │   ├── dashboard/        ← Overview + charts
    │   ├── listings/         ← CRUD food listings
    │   ├── orders/           ← Manage reservations
    │   ├── analytics/        ← Deep analytics + charts
    │   ├── reviews/          ← Customer reviews
    │   └── profile/          ← Store profile settings
    ├── src/components/       ← UI kit + Sidebar layout
    ├── src/lib/api.ts        ← Typed axios client
    ├── src/store/auth.ts     ← Zustand auth store
    └── package.json
```

---

## 🚀 Quick Start

### 1. Database (PostgreSQL + PostGIS)

Recommended: [Neon.tech](https://neon.tech) — free serverless Postgres with PostGIS.

```bash
# Run schema migration first
psql $DATABASE_URL -f backend/db/migrations/001_schema.sql

# Run seed data (dev only)
psql $DATABASE_URL -f backend/db/migrations/002_seed.sql

# Or use npm script from /backend
cd backend && npm run migrate
```

### 2. Backend

```bash
cd backend
cp .env.example .env        # fill in values
npm install
npm run start:dev           # http://localhost:3000
# Swagger docs → http://localhost:3000/docs
```

### 3. Customer Flutter App

```bash
cd customer_app
flutter pub get
# Set API URL (edit lib/core/api/api_client.dart or use --dart-define)
flutter run
```

### 4. Vendor Flutter App

```bash
cd vendor_app
flutter pub get
flutter run
```

### 5. Vendor Web Dashboard

```bash
cd vendor_dashboard
cp .env.example .env.local
npm install
npm run dev                 # http://localhost:5174
```

---

## 🔑 Test Credentials (after running seed)

| Role     | Email                    | Password      |
|----------|--------------------------|---------------|
| Admin    | admin@resqmeal.com       | ResQMeal@123  |
| Vendor   | vendor@resqmeal.com      | ResQMeal@123  |
| Customer | customer@resqmeal.com    | ResQMeal@123  |

---

## 🏗️ Tech Stack

| Layer              | Technology                                      |
|--------------------|-------------------------------------------------|
| Backend            | NestJS 10, Passport JWT, Socket.io              |
| Database           | PostgreSQL + PostGIS (Neon)                     |
| Push Notifications | Firebase Cloud Messaging (FCM)                  |
| Customer App       | Flutter 3, Riverpod, GoRouter, Dio              |
| Vendor App         | Flutter 3, Riverpod, GoRouter, fl_chart         |
| Vendor Dashboard   | Next.js 14, React Query, Zustand, Recharts      |
| Real-time          | Socket.io WebSockets                            |
| Maps               | Google Maps API                                 |

---

## 🗺️ API Endpoints

```
Auth
  POST  /api/auth/register
  POST  /api/auth/login
  POST  /api/auth/refresh
  GET   /api/auth/google
  GET   /api/auth/me
  PATCH /api/auth/fcm-token

Stores
  POST  /api/stores
  GET   /api/stores/mine
  GET   /api/stores/:id
  PATCH /api/stores/:id
  GET   /api/stores/search

Listings
  GET   /api/listings/nearby?lat=&lng=&radius_km=&sort=&dietary=&max_price=
  GET   /api/listings/:id
  POST  /api/stores/:storeId/listings
  PATCH /api/listings/:id
  DELETE /api/listings/:id
  GET   /api/stores/:storeId/listings

Reservations
  POST  /api/reservations
  GET   /api/reservations/me
  DELETE /api/reservations/:id
  PATCH /api/reservations/:id/collected
  PATCH /api/reservations/:id/no-show
  GET   /api/reservations/store/:storeId

Reviews
  POST  /api/reviews
  GET   /api/stores/:id/reviews

Favorites
  GET   /api/favorites
  POST  /api/favorites/:storeId
  GET   /api/favorites/:storeId

Notifications
  GET   /api/notifications
  PATCH /api/notifications/read-all

Analytics
  GET   /api/analytics/:storeId?period=30d

Users
  GET   /api/users/profile
  PATCH /api/users/profile
  PATCH /api/users/location

Chat (REST)
  GET   /api/chats
  POST  /api/chats/start
  GET   /api/chats/:chatId/messages

Chat (WebSocket) → ws://host/chat
  Events: join_chat, send_message, typing
  Receive: new_message, chat_notification, user_typing
```

---

## 🎨 Brand

- **Green** `#5ea820` — primary actions, success
- **Orange** `#ff8c00` — prices, vendor accent, CTAs
- **Yellow** `#ffd100` — star ratings, highlights
- **Fonts** — Poppins (headings), Nunito (body)

---

## 📱 App Features

### Customer App (Flutter)
- Location-based food discovery with PostGIS radius search
- Grid/list toggle with sort by distance, price, time, discount
- Dietary & allergen filters
- Real-time countdown timers on listings
- Reservation system with quantity picker
- Order history with QR code pickup
- Reviews & ratings
- Saved/favorite stores
- Push notifications (FCM)
- In-app chat with vendors

### Vendor App (Flutter)
- Store registration & profile management
- Quick listing creation with dietary/allergen tags
- Live order management (collected / no-show)
- Revenue & orders dashboard with fl_chart
- Real-time reservation notifications
- 4-tab bottom navigation

### Vendor Dashboard (Next.js)
- Full analytics with Recharts (area, bar, pie charts)
- Food rescue rate tracker with CO₂ impact
- Cumulative revenue trend
- Listing CRUD with image, pricing, dietary tags
- Order management table with bulk actions
- Customer reviews with star distribution
- Store profile editor

### Backend (NestJS)
- JWT + Google OAuth2 authentication
- PostGIS `ST_DWithin` geo queries for nearby listings
- Race-condition-safe reservations (`SELECT FOR UPDATE`)
- 8 PostgreSQL triggers (qty sync, rating avg, chat unread)
- Firebase FCM push (multicast to 500 tokens/batch)
- Socket.io real-time chat with room management
- Swagger docs at `/docs` in dev mode
- Throttling, helmet security, CORS
