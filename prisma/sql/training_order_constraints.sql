ALTER TABLE "program_workouts"
ADD CONSTRAINT "program_workouts_positive_day_number_check"
CHECK ("day_number" > 0);

ALTER TABLE "program_workouts"
ADD CONSTRAINT "program_workouts_non_negative_sort_order_check"
CHECK ("sort_order" >= 0);

ALTER TABLE "program_exercises"
ADD CONSTRAINT "program_exercises_non_negative_sort_order_check"
CHECK ("sort_order" >= 0);

ALTER TABLE "exercise_logs"
ADD CONSTRAINT "exercise_logs_non_negative_sort_order_check"
CHECK ("sort_order" >= 0);