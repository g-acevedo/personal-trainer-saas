ALTER TABLE "plan_versions"
ADD CONSTRAINT "plan_version_positive_version_check"
CHECK ("version" > 0);

ALTER TABLE "plan_versions"
ADD CONSTRAINT "plan_version_non_negative_price_check"
CHECK ("price" >= 0);

ALTER TABLE "plan_versions"
ADD CONSTRAINT "plan_version_non_negative_trial_days_check"
CHECK ("trial_days" >= 0);

ALTER TABLE "plan_versions"
ADD CONSTRAINT "plan_version_positive_active_clients_check"
CHECK ("max_active_clients" > 0);

ALTER TABLE "plan_versions"
ADD CONSTRAINT "plan_version_non_negative_staff_users_check"
CHECK ("max_staff_users" >= 0);