ALTER TABLE "payments"
ADD CONSTRAINT "payments_positive_amount_check"
CHECK ("amount" > 0);