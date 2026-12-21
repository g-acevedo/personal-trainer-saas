ALTER TABLE "availability_rules"
ADD CONSTRAINT "availability_rules_day_of_week_check"
CHECK ("day_of_week" BETWEEN 0 AND 6);

ALTER TABLE "availability_rules"
ADD CONSTRAINT "availability_rules_start_minute_check"
CHECK ("start_minute" BETWEEN 0 AND 1439);

ALTER TABLE "availability_rules"
ADD CONSTRAINT "availability_rules_end_minute_check"
CHECK ("end_minute" BETWEEN 1 AND 1440);

ALTER TABLE "availability_rules"
ADD CONSTRAINT "availability_rules_time_range_check"
CHECK ("start_minute" < "end_minute");

ALTER TABLE "availability_rules"
ADD CONSTRAINT "availability_rules_effective_dates_check"
CHECK (
  "effective_from" IS NULL
  OR "effective_until" IS NULL
  OR "effective_until" >= "effective_from"
);