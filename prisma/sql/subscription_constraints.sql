CREATE UNIQUE INDEX "subscriptions_one_current_per_organization"
ON "subscriptions" ("organization_id")
WHERE "status" IN (
  'TRIALING',
  'ACTIVE',
  'PAST_DUE',
  'SUSPENDED'
);