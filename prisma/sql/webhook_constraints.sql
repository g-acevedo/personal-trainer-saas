ALTER TABLE "webhook_events"
ADD CONSTRAINT "webhook_events_non_negative_attempt_count_check"
CHECK ("attempt_count" >= 0);