ALTER TABLE "appointments"
ADD CONSTRAINT "appointments_valid_time_range_check"
CHECK ("ends_at" > "starts_at");