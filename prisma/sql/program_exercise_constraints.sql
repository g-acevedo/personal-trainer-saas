ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_positive_sets_check"
CHECK ("sets" > 0);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_positive_reps_check"
CHECK (
  ("reps_min" IS NULL OR "reps_min" > 0)
  AND
  ("reps_max" IS NULL OR "reps_max" > 0)
);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_valid_reps_range_check"
CHECK (
  "reps_min" IS NULL
  OR "reps_max" IS NULL
  OR "reps_max" >= "reps_min"
);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_non_negative_target_weight_check"
CHECK ("target_weight" IS NULL OR "target_weight" >= 0);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_positive_duration_check"
CHECK (
  "target_duration_seconds" IS NULL
  OR "target_duration_seconds" > 0
);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_positive_distance_check"
CHECK (
  "target_distance_meters" IS NULL
  OR "target_distance_meters" > 0
);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_non_negative_rest_check"
CHECK ("rest_seconds" IS NULL OR "rest_seconds" >= 0);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_valid_rpe_check"
CHECK ("target_rpe" IS NULL OR "target_rpe" BETWEEN 0 AND 10);