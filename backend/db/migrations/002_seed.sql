-- ResQMeal — 002_seed.sql  (development only)
-- Default password for all seeds: ResQMeal@123 (bcrypt hash below)

INSERT INTO users (id,name,email,password_hash,role,is_verified) VALUES
  ('00000000-0000-0000-0000-000000000001','Admin','admin@resqmeal.com','$2b$12$K8GpYbBXpjPPfSPi67hHMOXvtu6lbNavNH8MsBtnFNIh6jVHFopGq','admin',TRUE),
  ('00000000-0000-0000-0000-000000000002','Ahmad Bakery Owner','vendor@resqmeal.com','$2b$12$K8GpYbBXpjPPfSPi67hHMOXvtu6lbNavNH8MsBtnFNIh6jVHFopGq','vendor',TRUE),
  ('00000000-0000-0000-0000-000000000003','Sarah Lim','customer@resqmeal.com','$2b$12$K8GpYbBXpjPPfSPi67hHMOXvtu6lbNavNH8MsBtnFNIh6jVHFopGq','customer',TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO stores (id,user_id,store_name,description,address,latitude,longitude,is_verified,is_active,tags) VALUES
  ('10000000-0000-0000-0000-000000000001','00000000-0000-0000-0000-000000000002',
   'Ahmad Bakery','Fresh baked goods rescued daily.',
   'Jalan SS2/75, SS2, 47300 Petaling Jaya',3.1148,101.6251,TRUE,TRUE,
   ARRAY['bakery','bread','pastry'])
ON CONFLICT DO NOTHING;

INSERT INTO food_listings (store_id,title,description,original_price,discounted_price,
  quantity_total,quantity_available,pickup_start,pickup_end,status,dietary_tags) VALUES
  ('10000000-0000-0000-0000-000000000001','Mixed Pastry Rescue Box',
   'Assorted croissants, muffins and danish.',
   25.00,10.00,8,8,NOW()+INTERVAL '1 hour',NOW()+INTERVAL '4 hours','active',ARRAY['vegetarian'])
ON CONFLICT DO NOTHING;
