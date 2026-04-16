-- ============================================================
-- ResQMeal — 001_schema.sql
-- Run: psql $DATABASE_URL -f db/migrations/001_schema.sql
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "postgis";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ── ENUMS ────────────────────────────────────────────────────
CREATE TYPE user_role        AS ENUM ('customer','vendor','admin');
CREATE TYPE listing_status   AS ENUM ('active','sold_out','expired','cancelled');
CREATE TYPE reservation_status AS ENUM ('reserved','collected','cancelled','no_show');
CREATE TYPE notif_type       AS ENUM ('new_listing','reservation_confirmed','reservation_reminder','order_collected','new_message','system');

-- ── USERS ────────────────────────────────────────────────────
CREATE TABLE users (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255),
  google_id     VARCHAR(255) UNIQUE,
  role          user_role NOT NULL DEFAULT 'customer',
  phone         VARCHAR(30),
  avatar_url    VARCHAR(500),
  fcm_token     VARCHAR(500),
  is_verified   BOOLEAN NOT NULL DEFAULT FALSE,
  is_active     BOOLEAN NOT NULL DEFAULT TRUE,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_users_email     ON users(email);
CREATE INDEX idx_users_google_id ON users(google_id) WHERE google_id IS NOT NULL;
CREATE INDEX idx_users_role      ON users(role);

-- ── STORES ───────────────────────────────────────────────────
CREATE TABLE stores (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id         UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  store_name      VARCHAR(150) NOT NULL,
  description     TEXT,
  address         TEXT NOT NULL,
  latitude        DOUBLE PRECISION NOT NULL,
  longitude       DOUBLE PRECISION NOT NULL,
  location        GEOGRAPHY(Point,4326),
  logo_url        VARCHAR(500),
  banner_url      VARCHAR(500),
  phone           VARCHAR(30),
  rating_avg      NUMERIC(3,2) NOT NULL DEFAULT 0,
  rating_count    INTEGER NOT NULL DEFAULT 0,
  is_verified     BOOLEAN NOT NULL DEFAULT FALSE,
  is_active       BOOLEAN NOT NULL DEFAULT TRUE,
  operating_hours JSONB,
  tags            TEXT[],
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_stores_user_id  ON stores(user_id);
CREATE INDEX idx_stores_location ON stores USING GIST(location);
CREATE INDEX idx_stores_name_gin ON stores USING GIN(store_name gin_trgm_ops);

CREATE OR REPLACE FUNCTION trg_store_location_fn() RETURNS TRIGGER AS $$
BEGIN
  NEW.location := ST_SetSRID(ST_MakePoint(NEW.longitude,NEW.latitude),4326)::geography;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_store_location
  BEFORE INSERT OR UPDATE OF latitude,longitude ON stores
  FOR EACH ROW EXECUTE FUNCTION trg_store_location_fn();

-- ── FOOD LISTINGS ─────────────────────────────────────────────
CREATE TABLE food_listings (
  id                 UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  store_id           UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  title              VARCHAR(200) NOT NULL,
  description        TEXT,
  image_url          VARCHAR(500),
  original_price     NUMERIC(10,2) NOT NULL CHECK (original_price >= 0),
  discounted_price   NUMERIC(10,2) NOT NULL CHECK (discounted_price >= 0),
  discount_pct       NUMERIC(5,2) GENERATED ALWAYS AS (
                       ROUND((1 - discounted_price / NULLIF(original_price,0)) * 100, 2)
                     ) STORED,
  quantity_total     INTEGER NOT NULL CHECK (quantity_total > 0),
  quantity_available INTEGER NOT NULL CHECK (quantity_available >= 0),
  pickup_start       TIMESTAMPTZ NOT NULL,
  pickup_end         TIMESTAMPTZ NOT NULL,
  status             listing_status NOT NULL DEFAULT 'active',
  allergens          TEXT[],
  dietary_tags       TEXT[],
  created_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at         TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_pickup   CHECK (pickup_end > pickup_start),
  CONSTRAINT chk_discount CHECK (discounted_price <= original_price),
  CONSTRAINT chk_qty      CHECK (quantity_available <= quantity_total)
);
CREATE INDEX idx_listings_store  ON food_listings(store_id);
CREATE INDEX idx_listings_active ON food_listings(status, pickup_end) WHERE status='active';
CREATE INDEX idx_listings_price  ON food_listings(discounted_price);

-- ── RESERVATIONS ─────────────────────────────────────────────
CREATE TABLE reservations (
  id           UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  listing_id   UUID NOT NULL REFERENCES food_listings(id) ON DELETE CASCADE,
  store_id     UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  quantity     INTEGER NOT NULL DEFAULT 1 CHECK (quantity > 0),
  total_price  NUMERIC(10,2) NOT NULL,
  status       reservation_status NOT NULL DEFAULT 'reserved',
  notes        TEXT,
  qr_code      VARCHAR(500),
  reserved_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  collected_at TIMESTAMPTZ,
  cancelled_at TIMESTAMPTZ,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_res_user    ON reservations(user_id);
CREATE INDEX idx_res_store   ON reservations(store_id);
CREATE INDEX idx_res_listing ON reservations(listing_id);
CREATE INDEX idx_res_status  ON reservations(status);

-- Decrement qty on reserve
CREATE OR REPLACE FUNCTION trg_res_insert_fn() RETURNS TRIGGER AS $$
BEGIN
  UPDATE food_listings SET
    quantity_available = quantity_available - NEW.quantity,
    status = CASE WHEN (quantity_available - NEW.quantity) <= 0 THEN 'sold_out' ELSE status END,
    updated_at = NOW()
  WHERE id = NEW.listing_id;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_res_insert
  AFTER INSERT ON reservations FOR EACH ROW EXECUTE FUNCTION trg_res_insert_fn();

-- Restore qty on cancel/no-show
CREATE OR REPLACE FUNCTION trg_res_cancel_fn() RETURNS TRIGGER AS $$
BEGIN
  IF NEW.status IN ('cancelled','no_show') AND OLD.status = 'reserved' THEN
    UPDATE food_listings SET
      quantity_available = LEAST(quantity_available + OLD.quantity, quantity_total),
      status = CASE WHEN status = 'sold_out' AND (quantity_available + OLD.quantity) > 0 THEN 'active' ELSE status END,
      updated_at = NOW()
    WHERE id = OLD.listing_id AND status IN ('active','sold_out');
  END IF;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_res_cancel
  AFTER UPDATE OF status ON reservations FOR EACH ROW EXECUTE FUNCTION trg_res_cancel_fn();

-- ── REVIEWS ──────────────────────────────────────────────────
CREATE TABLE reviews (
  id             UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id        UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  store_id       UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  reservation_id UUID REFERENCES reservations(id) ON DELETE SET NULL,
  rating         SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment        TEXT,
  is_flagged     BOOLEAN NOT NULL DEFAULT FALSE,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, reservation_id)
);
CREATE INDEX idx_reviews_store ON reviews(store_id);

CREATE OR REPLACE FUNCTION trg_rating_fn() RETURNS TRIGGER AS $$
DECLARE sid UUID;
BEGIN
  sid := COALESCE(NEW.store_id, OLD.store_id);
  UPDATE stores SET
    rating_avg   = (SELECT COALESCE(AVG(rating),0) FROM reviews WHERE store_id=sid AND is_flagged=FALSE),
    rating_count = (SELECT COUNT(*) FROM reviews WHERE store_id=sid AND is_flagged=FALSE),
    updated_at   = NOW()
  WHERE id = sid;
  RETURN COALESCE(NEW,OLD);
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_rating
  AFTER INSERT OR UPDATE OR DELETE ON reviews
  FOR EACH ROW EXECUTE FUNCTION trg_rating_fn();

-- ── FAVORITES ────────────────────────────────────────────────
CREATE TABLE favorites (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  store_id   UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, store_id)
);
CREATE INDEX idx_fav_user ON favorites(user_id);

-- ── NOTIFICATIONS ────────────────────────────────────────────
CREATE TABLE notifications (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title      VARCHAR(200) NOT NULL,
  message    TEXT NOT NULL,
  type       notif_type NOT NULL,
  data       JSONB,
  is_read    BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_notif_user   ON notifications(user_id);
CREATE INDEX idx_notif_unread ON notifications(user_id,is_read) WHERE is_read=FALSE;

-- ── CHATS & MESSAGES ─────────────────────────────────────────
CREATE TABLE chats (
  id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  customer_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  vendor_id       UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  store_id        UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  reservation_id  UUID REFERENCES reservations(id) ON DELETE SET NULL,
  last_message    TEXT,
  last_message_at TIMESTAMPTZ,
  customer_unread INTEGER NOT NULL DEFAULT 0,
  vendor_unread   INTEGER NOT NULL DEFAULT 0,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(customer_id, store_id, reservation_id)
);
CREATE INDEX idx_chats_customer ON chats(customer_id);
CREATE INDEX idx_chats_vendor   ON chats(vendor_id);

CREATE TABLE messages (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  chat_id    UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
  sender_id  UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  message    TEXT NOT NULL,
  is_read    BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_msg_chat ON messages(chat_id, created_at);

CREATE OR REPLACE FUNCTION trg_msg_fn() RETURNS TRIGGER AS $$
BEGIN
  UPDATE chats SET
    last_message    = NEW.message,
    last_message_at = NEW.created_at,
    customer_unread = CASE WHEN NEW.sender_id != customer_id THEN customer_unread+1 ELSE customer_unread END,
    vendor_unread   = CASE WHEN NEW.sender_id != vendor_id   THEN vendor_unread+1   ELSE vendor_unread   END,
    updated_at      = NOW()
  WHERE id = NEW.chat_id;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_msg
  AFTER INSERT ON messages FOR EACH ROW EXECUTE FUNCTION trg_msg_fn();

-- ── USER LOCATIONS ───────────────────────────────────────────
CREATE TABLE user_locations (
  id         UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id    UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  latitude   DOUBLE PRECISION NOT NULL,
  longitude  DOUBLE PRECISION NOT NULL,
  location   GEOGRAPHY(Point,4326),
  radius_km  NUMERIC(5,1) NOT NULL DEFAULT 5.0 CHECK (radius_km BETWEEN 0.5 AND 50),
  is_default BOOLEAN NOT NULL DEFAULT TRUE,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_ul_user     ON user_locations(user_id);
CREATE INDEX idx_ul_location ON user_locations USING GIST(location);

CREATE OR REPLACE FUNCTION trg_ul_fn() RETURNS TRIGGER AS $$
BEGIN
  NEW.location := ST_SetSRID(ST_MakePoint(NEW.longitude,NEW.latitude),4326)::geography;
  RETURN NEW;
END; $$ LANGUAGE plpgsql;
CREATE TRIGGER trg_ul
  BEFORE INSERT OR UPDATE OF latitude,longitude ON user_locations
  FOR EACH ROW EXECUTE FUNCTION trg_ul_fn();

-- ── ANALYTICS ────────────────────────────────────────────────
CREATE TABLE analytics (
  id            UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  store_id      UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
  date          DATE NOT NULL,
  total_sales   INTEGER NOT NULL DEFAULT 0,
  total_revenue NUMERIC(12,2) NOT NULL DEFAULT 0,
  items_sold    INTEGER NOT NULL DEFAULT 0,
  items_wasted  INTEGER NOT NULL DEFAULT 0,
  no_show_count INTEGER NOT NULL DEFAULT 0,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(store_id, date)
);
CREATE INDEX idx_analytics_store_date ON analytics(store_id,date DESC);

-- ── UPDATED_AT TRIGGERS ──────────────────────────────────────
CREATE OR REPLACE FUNCTION set_updated_at() RETURNS TRIGGER AS $$
BEGIN NEW.updated_at := NOW(); RETURN NEW; END; $$ LANGUAGE plpgsql;

CREATE TRIGGER t_users_ua   BEFORE UPDATE ON users        FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER t_stores_ua  BEFORE UPDATE ON stores       FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER t_listing_ua BEFORE UPDATE ON food_listings FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER t_res_ua     BEFORE UPDATE ON reservations  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER t_chats_ua   BEFORE UPDATE ON chats         FOR EACH ROW EXECUTE FUNCTION set_updated_at();
CREATE TRIGGER t_anal_ua    BEFORE UPDATE ON analytics      FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- ── VIEWS ────────────────────────────────────────────────────
CREATE VIEW v_active_listings AS
SELECT fl.*, s.store_name, s.logo_url AS store_logo, s.rating_avg,
       s.rating_count, s.latitude AS store_lat, s.longitude AS store_lng,
       s.location AS store_location, s.tags AS store_tags, s.address AS store_address
FROM food_listings fl JOIN stores s ON s.id=fl.store_id
WHERE fl.status='active' AND fl.pickup_end > NOW() AND s.is_active=TRUE;
