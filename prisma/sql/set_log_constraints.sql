ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_positive_set_number_check"
CHECK ("set_number" > 0);

ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_non_negative_reps_check"
CHECK ("actual_reps" IS NULL OR "actual_reps" >= 0);

ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_non_negative_weight_check"
CHECK ("actual_weight" IS NULL OR "actual_weight" >= 0);

ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_non_negative_duration_check"
CHECK (
  "actual_duration_seconds" IS NULL
  OR "actual_duration_seconds" >= 0
);

ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_non_negative_distance_check"
CHECK (
  "actual_distance_meters" IS NULL
  OR "actual_distance_meters" >= 0
);

ALTER TABLE "set_logs"
ADD CONSTRAINT "set_logs_valid_rpe_check"
CHECK ("actual_rpe" IS NULL OR "actual_rpe" BETWEEN 0 AND 10);