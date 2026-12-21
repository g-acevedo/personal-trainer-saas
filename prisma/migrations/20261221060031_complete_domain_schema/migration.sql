-- CreateEnum
CREATE TYPE "exercise_status" AS ENUM ('ACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "training_program_status" AS ENUM ('DRAFT', 'ACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "program_version_status" AS ENUM ('DRAFT', 'PUBLISHED', 'RETIRED');

-- CreateEnum
CREATE TYPE "program_assignment_status" AS ENUM ('ACTIVE', 'PAUSED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "workout_session_status" AS ENUM ('IN_PROGRESS', 'COMPLETED', 'PARTIAL', 'SKIPPED', 'ABANDONED');

-- CreateEnum
CREATE TYPE "exercise_log_status" AS ENUM ('COMPLETED', 'PARTIAL', 'SKIPPED');

-- CreateEnum
CREATE TYPE "exercise_side" AS ENUM ('BILATERAL', 'LEFT', 'RIGHT', 'ALTERNATING');

-- CreateEnum
CREATE TYPE "measurement_type" AS ENUM ('WEIGHT', 'BODY_FAT_PERCENTAGE', 'CHEST', 'WAIST', 'HIPS', 'LEFT_ARM', 'RIGHT_ARM', 'LEFT_THIGH', 'RIGHT_THIGH', 'NECK', 'OTHER');

-- CreateEnum
CREATE TYPE "appointment_status" AS ENUM ('REQUESTED', 'CONFIRMED', 'CANCELLED', 'COMPLETED', 'NO_SHOW');

-- CreateEnum
CREATE TYPE "appointment_modality" AS ENUM ('ONLINE', 'IN_PERSON');

-- CreateEnum
CREATE TYPE "billing_interval" AS ENUM ('MONTHLY', 'YEARLY');

-- CreateEnum
CREATE TYPE "subscription_status" AS ENUM ('TRIALING', 'ACTIVE', 'PAST_DUE', 'CANCELED', 'EXPIRED', 'SUSPENDED');

-- CreateEnum
CREATE TYPE "payment_provider" AS ENUM ('MERCADO_PAGO', 'MANUAL');

-- CreateEnum
CREATE TYPE "payment_status" AS ENUM ('PENDING', 'APPROVED', 'FAILED', 'REFUNDED', 'PARTIALLY_REFUNDED');

-- CreateEnum
CREATE TYPE "webhook_status" AS ENUM ('RECEIVED', 'PROCESSED', 'FAILED', 'IGNORED');

-- CreateTable
CREATE TABLE "exercises" (
    "id" UUID NOT NULL,
    "organization_id" UUID,
    "created_by_user_id" UUID,
    "name" VARCHAR(120) NOT NULL,
    "description" TEXT,
    "instructions" TEXT,
    "primary_muscle_group" VARCHAR(80),
    "equipment" VARCHAR(80),
    "video_url" VARCHAR(2048),
    "status" "exercise_status" NOT NULL DEFAULT 'ACTIVE',
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "exercises_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "training_programs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "created_by_user_id" UUID NOT NULL,
    "name" VARCHAR(120) NOT NULL,
    "description" TEXT,
    "status" "training_program_status" NOT NULL DEFAULT 'DRAFT',
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "training_programs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_versions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "program_id" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "status" "program_version_status" NOT NULL DEFAULT 'DRAFT',
    "change_notes" TEXT,
    "published_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "program_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_workouts" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "program_version_id" UUID NOT NULL,
    "name" VARCHAR(120) NOT NULL,
    "description" TEXT,
    "day_number" INTEGER NOT NULL,
    "sort_order" INTEGER NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "program_workouts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_exercises" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "program_workout_id" UUID NOT NULL,
    "exercise_id" UUID NOT NULL,
    "sort_order" INTEGER NOT NULL,
    "exercise_name" VARCHAR(120) NOT NULL,
    "exercise_description" TEXT,
    "sets" INTEGER NOT NULL,
    "reps_min" INTEGER,
    "reps_max" INTEGER,
    "target_weight" DECIMAL(10,3),
    "weight_unit" VARCHAR(8),
    "target_duration_seconds" INTEGER,
    "target_distance_meters" DECIMAL(10,3),
    "rest_seconds" INTEGER,
    "target_rpe" DECIMAL(3,1),
    "tempo" VARCHAR(20),
    "is_optional" BOOLEAN NOT NULL DEFAULT false,
    "side" "exercise_side" NOT NULL DEFAULT 'BILATERAL',
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "program_exercises_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "program_assignments" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "client_profile_id" UUID NOT NULL,
    "program_version_id" UUID NOT NULL,
    "assigned_by_user_id" UUID NOT NULL,
    "status" "program_assignment_status" NOT NULL DEFAULT 'ACTIVE',
    "starts_at" TIMESTAMPTZ(3) NOT NULL,
    "ends_at" TIMESTAMPTZ(3),
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "program_assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workout_sessions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "assignment_id" UUID NOT NULL,
    "client_profile_id" UUID NOT NULL,
    "program_workout_id" UUID NOT NULL,
    "status" "workout_session_status" NOT NULL DEFAULT 'IN_PROGRESS',
    "started_at" TIMESTAMPTZ(3),
    "completed_at" TIMESTAMPTZ(3),
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "workout_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "exercise_logs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "workout_session_id" UUID NOT NULL,
    "program_exercise_id" UUID NOT NULL,
    "status" "exercise_log_status" NOT NULL DEFAULT 'COMPLETED',
    "sort_order" INTEGER NOT NULL,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "exercise_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "set_logs" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "exercise_log_id" UUID NOT NULL,
    "set_number" INTEGER NOT NULL,
    "actual_reps" INTEGER,
    "actual_weight" DECIMAL(10,3),
    "weight_unit" VARCHAR(8),
    "actual_duration_seconds" INTEGER,
    "actual_distance_meters" DECIMAL(10,3),
    "actual_rpe" DECIMAL(3,1),
    "side" "exercise_side" NOT NULL DEFAULT 'BILATERAL',
    "completed_at" TIMESTAMPTZ(3),
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "set_logs_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "progress_checkins" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "client_profile_id" UUID NOT NULL,
    "created_by_user_id" UUID,
    "recorded_at" TIMESTAMPTZ(3) NOT NULL,
    "notes" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "progress_checkins_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "measurements" (
    "id" UUID NOT NULL,
    "checkin_id" UUID NOT NULL,
    "type" "measurement_type" NOT NULL,
    "value" DECIMAL(10,3) NOT NULL,
    "unit" VARCHAR(16) NOT NULL,
    "label" VARCHAR(80),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "measurements_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "availability_rules" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "coach_user_id" UUID NOT NULL,
    "day_of_week" INTEGER NOT NULL,
    "start_minute" INTEGER NOT NULL,
    "end_minute" INTEGER NOT NULL,
    "effective_from" DATE,
    "effective_until" DATE,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "availability_rules_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "appointments" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "client_profile_id" UUID NOT NULL,
    "coach_user_id" UUID NOT NULL,
    "starts_at" TIMESTAMPTZ(3) NOT NULL,
    "ends_at" TIMESTAMPTZ(3) NOT NULL,
    "status" "appointment_status" NOT NULL DEFAULT 'REQUESTED',
    "modality" "appointment_modality" NOT NULL,
    "meeting_url" VARCHAR(2048),
    "location" VARCHAR(255),
    "notes" TEXT,
    "cancellation_reason" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "appointments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plans" (
    "id" UUID NOT NULL,
    "name" VARCHAR(80) NOT NULL,
    "slug" VARCHAR(80) NOT NULL,
    "description" TEXT,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "plans_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plan_versions" (
    "id" UUID NOT NULL,
    "plan_id" UUID NOT NULL,
    "version" INTEGER NOT NULL,
    "price" DECIMAL(19,4) NOT NULL,
    "currency" VARCHAR(3) NOT NULL DEFAULT 'ARS',
    "billing_interval" "billing_interval" NOT NULL,
    "trial_days" INTEGER NOT NULL DEFAULT 14,
    "max_active_clients" INTEGER NOT NULL,
    "max_staff_users" INTEGER NOT NULL DEFAULT 0,
    "is_active" BOOLEAN NOT NULL DEFAULT true,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "plan_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "subscriptions" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "plan_version_id" UUID NOT NULL,
    "status" "subscription_status" NOT NULL DEFAULT 'TRIALING',
    "provider" "payment_provider" NOT NULL DEFAULT 'MERCADO_PAGO',
    "provider_subscription_id" VARCHAR(255),
    "started_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "trial_starts_at" TIMESTAMPTZ(3),
    "trial_ends_at" TIMESTAMPTZ(3),
    "current_period_starts_at" TIMESTAMPTZ(3),
    "current_period_ends_at" TIMESTAMPTZ(3),
    "cancel_at_period_end" BOOLEAN NOT NULL DEFAULT false,
    "canceled_at" TIMESTAMPTZ(3),
    "ended_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "subscriptions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "payments" (
    "id" UUID NOT NULL,
    "subscription_id" UUID NOT NULL,
    "provider" "payment_provider" NOT NULL DEFAULT 'MERCADO_PAGO',
    "provider_payment_id" VARCHAR(255),
    "external_reference" VARCHAR(255),
    "amount" DECIMAL(19,4) NOT NULL,
    "currency" VARCHAR(3) NOT NULL DEFAULT 'ARS',
    "status" "payment_status" NOT NULL DEFAULT 'PENDING',
    "paid_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "payments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "webhook_events" (
    "id" UUID NOT NULL,
    "provider" "payment_provider" NOT NULL,
    "event_id" VARCHAR(255) NOT NULL,
    "event_type" VARCHAR(120) NOT NULL,
    "resource_id" VARCHAR(255),
    "live_mode" BOOLEAN,
    "status" "webhook_status" NOT NULL DEFAULT 'RECEIVED',
    "payload" JSONB NOT NULL,
    "attempt_count" INTEGER NOT NULL DEFAULT 0,
    "last_attempt_at" TIMESTAMPTZ(3),
    "processed_at" TIMESTAMPTZ(3),
    "error_message" TEXT,
    "received_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "webhook_events_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "audit_logs" (
    "id" UUID NOT NULL,
    "organization_id" UUID,
    "actor_user_id" UUID,
    "action" VARCHAR(120) NOT NULL,
    "entity_type" VARCHAR(100) NOT NULL,
    "entity_id" VARCHAR(255) NOT NULL,
    "metadata" JSONB,
    "ip_address" VARCHAR(45),
    "user_agent" TEXT,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "audit_logs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "exercises_organization_id_status_name_idx" ON "exercises"("organization_id", "status", "name");

-- CreateIndex
CREATE INDEX "exercises_status_name_idx" ON "exercises"("status", "name");

-- CreateIndex
CREATE INDEX "training_programs_organization_id_status_created_at_idx" ON "training_programs"("organization_id", "status", "created_at");

-- CreateIndex
CREATE UNIQUE INDEX "training_programs_organization_id_id_key" ON "training_programs"("organization_id", "id");

-- CreateIndex
CREATE INDEX "program_versions_organization_id_program_id_status_idx" ON "program_versions"("organization_id", "program_id", "status");

-- CreateIndex
CREATE UNIQUE INDEX "program_versions_organization_id_id_key" ON "program_versions"("organization_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "program_versions_program_id_version_key" ON "program_versions"("program_id", "version");

-- CreateIndex
CREATE INDEX "program_workouts_organization_id_program_version_id_day_num_idx" ON "program_workouts"("organization_id", "program_version_id", "day_number");

-- CreateIndex
CREATE UNIQUE INDEX "program_workouts_organization_id_id_key" ON "program_workouts"("organization_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "program_workouts_program_version_id_sort_order_key" ON "program_workouts"("program_version_id", "sort_order");

-- CreateIndex
CREATE INDEX "program_exercises_exercise_id_idx" ON "program_exercises"("exercise_id");

-- CreateIndex
CREATE UNIQUE INDEX "program_exercises_organization_id_id_key" ON "program_exercises"("organization_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "program_exercises_program_workout_id_sort_order_key" ON "program_exercises"("program_workout_id", "sort_order");

-- CreateIndex
CREATE INDEX "program_assignments_organization_id_client_profile_id_statu_idx" ON "program_assignments"("organization_id", "client_profile_id", "status");

-- CreateIndex
CREATE INDEX "program_assignments_organization_id_program_version_id_idx" ON "program_assignments"("organization_id", "program_version_id");

-- CreateIndex
CREATE INDEX "program_assignments_assigned_by_user_id_idx" ON "program_assignments"("assigned_by_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "program_assignments_organization_id_id_key" ON "program_assignments"("organization_id", "id");

-- CreateIndex
CREATE INDEX "workout_sessions_organization_id_client_profile_id_started__idx" ON "workout_sessions"("organization_id", "client_profile_id", "started_at");

-- CreateIndex
CREATE INDEX "workout_sessions_organization_id_assignment_id_status_idx" ON "workout_sessions"("organization_id", "assignment_id", "status");

-- CreateIndex
CREATE INDEX "workout_sessions_organization_id_program_workout_id_idx" ON "workout_sessions"("organization_id", "program_workout_id");

-- CreateIndex
CREATE UNIQUE INDEX "workout_sessions_organization_id_id_key" ON "workout_sessions"("organization_id", "id");

-- CreateIndex
CREATE INDEX "exercise_logs_organization_id_workout_session_id_idx" ON "exercise_logs"("organization_id", "workout_session_id");

-- CreateIndex
CREATE UNIQUE INDEX "exercise_logs_organization_id_id_key" ON "exercise_logs"("organization_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "exercise_logs_workout_session_id_program_exercise_id_key" ON "exercise_logs"("workout_session_id", "program_exercise_id");

-- CreateIndex
CREATE INDEX "set_logs_organization_id_exercise_log_id_idx" ON "set_logs"("organization_id", "exercise_log_id");

-- CreateIndex
CREATE UNIQUE INDEX "set_logs_exercise_log_id_set_number_key" ON "set_logs"("exercise_log_id", "set_number");

-- CreateIndex
CREATE INDEX "progress_checkins_organization_id_client_profile_id_recorde_idx" ON "progress_checkins"("organization_id", "client_profile_id", "recorded_at");

-- CreateIndex
CREATE INDEX "progress_checkins_organization_id_recorded_at_idx" ON "progress_checkins"("organization_id", "recorded_at");

-- CreateIndex
CREATE INDEX "progress_checkins_created_by_user_id_idx" ON "progress_checkins"("created_by_user_id");

-- CreateIndex
CREATE UNIQUE INDEX "progress_checkins_organization_id_id_key" ON "progress_checkins"("organization_id", "id");

-- CreateIndex
CREATE INDEX "measurements_checkin_id_idx" ON "measurements"("checkin_id");

-- CreateIndex
CREATE UNIQUE INDEX "measurements_checkin_id_type_key" ON "measurements"("checkin_id", "type");

-- CreateIndex
CREATE INDEX "availability_rules_organization_id_coach_user_id_day_of_wee_idx" ON "availability_rules"("organization_id", "coach_user_id", "day_of_week", "is_active");

-- CreateIndex
CREATE INDEX "appointments_organization_id_starts_at_idx" ON "appointments"("organization_id", "starts_at");

-- CreateIndex
CREATE INDEX "appointments_organization_id_coach_user_id_starts_at_idx" ON "appointments"("organization_id", "coach_user_id", "starts_at");

-- CreateIndex
CREATE INDEX "appointments_organization_id_client_profile_id_starts_at_idx" ON "appointments"("organization_id", "client_profile_id", "starts_at");

-- CreateIndex
CREATE INDEX "appointments_organization_id_status_starts_at_idx" ON "appointments"("organization_id", "status", "starts_at");

-- CreateIndex
CREATE UNIQUE INDEX "plans_slug_key" ON "plans"("slug");

-- CreateIndex
CREATE INDEX "plan_versions_plan_id_is_active_idx" ON "plan_versions"("plan_id", "is_active");

-- CreateIndex
CREATE UNIQUE INDEX "plan_versions_plan_id_version_key" ON "plan_versions"("plan_id", "version");

-- CreateIndex
CREATE INDEX "subscriptions_organization_id_status_idx" ON "subscriptions"("organization_id", "status");

-- CreateIndex
CREATE INDEX "subscriptions_plan_version_id_idx" ON "subscriptions"("plan_version_id");

-- CreateIndex
CREATE UNIQUE INDEX "subscriptions_provider_provider_subscription_id_key" ON "subscriptions"("provider", "provider_subscription_id");

-- CreateIndex
CREATE INDEX "payments_subscription_id_created_at_idx" ON "payments"("subscription_id", "created_at");

-- CreateIndex
CREATE INDEX "payments_status_created_at_idx" ON "payments"("status", "created_at");

-- CreateIndex
CREATE INDEX "payments_external_reference_idx" ON "payments"("external_reference");

-- CreateIndex
CREATE UNIQUE INDEX "payments_provider_provider_payment_id_key" ON "payments"("provider", "provider_payment_id");

-- CreateIndex
CREATE INDEX "webhook_events_status_received_at_idx" ON "webhook_events"("status", "received_at");

-- CreateIndex
CREATE INDEX "webhook_events_provider_event_type_received_at_idx" ON "webhook_events"("provider", "event_type", "received_at");

-- CreateIndex
CREATE INDEX "webhook_events_resource_id_idx" ON "webhook_events"("resource_id");

-- CreateIndex
CREATE UNIQUE INDEX "webhook_events_provider_event_id_key" ON "webhook_events"("provider", "event_id");

-- CreateIndex
CREATE INDEX "audit_logs_organization_id_created_at_idx" ON "audit_logs"("organization_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_logs_actor_user_id_created_at_idx" ON "audit_logs"("actor_user_id", "created_at");

-- CreateIndex
CREATE INDEX "audit_logs_entity_type_entity_id_idx" ON "audit_logs"("entity_type", "entity_id");

-- CreateIndex
CREATE INDEX "audit_logs_created_at_idx" ON "audit_logs"("created_at");

-- AddForeignKey
ALTER TABLE "client_profiles" ADD CONSTRAINT "client_profiles_organization_id_user_id_fkey" FOREIGN KEY ("organization_id", "user_id") REFERENCES "memberships"("organization_id", "user_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercises" ADD CONSTRAINT "exercises_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercises" ADD CONSTRAINT "exercises_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_programs" ADD CONSTRAINT "training_programs_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "training_programs" ADD CONSTRAINT "training_programs_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_versions" ADD CONSTRAINT "program_versions_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_versions" ADD CONSTRAINT "program_versions_organization_id_program_id_fkey" FOREIGN KEY ("organization_id", "program_id") REFERENCES "training_programs"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_workouts" ADD CONSTRAINT "program_workouts_organization_id_program_version_id_fkey" FOREIGN KEY ("organization_id", "program_version_id") REFERENCES "program_versions"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_exercises" ADD CONSTRAINT "program_exercises_organization_id_program_workout_id_fkey" FOREIGN KEY ("organization_id", "program_workout_id") REFERENCES "program_workouts"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_exercises" ADD CONSTRAINT "program_exercises_exercise_id_fkey" FOREIGN KEY ("exercise_id") REFERENCES "exercises"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_assignments" ADD CONSTRAINT "program_assignments_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_assignments" ADD CONSTRAINT "program_assignments_organization_id_client_profile_id_fkey" FOREIGN KEY ("organization_id", "client_profile_id") REFERENCES "client_profiles"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_assignments" ADD CONSTRAINT "program_assignments_organization_id_program_version_id_fkey" FOREIGN KEY ("organization_id", "program_version_id") REFERENCES "program_versions"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "program_assignments" ADD CONSTRAINT "program_assignments_assigned_by_user_id_fkey" FOREIGN KEY ("assigned_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_organization_id_assignment_id_fkey" FOREIGN KEY ("organization_id", "assignment_id") REFERENCES "program_assignments"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_organization_id_client_profile_id_fkey" FOREIGN KEY ("organization_id", "client_profile_id") REFERENCES "client_profiles"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workout_sessions" ADD CONSTRAINT "workout_sessions_organization_id_program_workout_id_fkey" FOREIGN KEY ("organization_id", "program_workout_id") REFERENCES "program_workouts"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_logs" ADD CONSTRAINT "exercise_logs_organization_id_workout_session_id_fkey" FOREIGN KEY ("organization_id", "workout_session_id") REFERENCES "workout_sessions"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "exercise_logs" ADD CONSTRAINT "exercise_logs_organization_id_program_exercise_id_fkey" FOREIGN KEY ("organization_id", "program_exercise_id") REFERENCES "program_exercises"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "set_logs" ADD CONSTRAINT "set_logs_organization_id_exercise_log_id_fkey" FOREIGN KEY ("organization_id", "exercise_log_id") REFERENCES "exercise_logs"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "progress_checkins" ADD CONSTRAINT "progress_checkins_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "progress_checkins" ADD CONSTRAINT "progress_checkins_organization_id_client_profile_id_fkey" FOREIGN KEY ("organization_id", "client_profile_id") REFERENCES "client_profiles"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "progress_checkins" ADD CONSTRAINT "progress_checkins_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "measurements" ADD CONSTRAINT "measurements_checkin_id_fkey" FOREIGN KEY ("checkin_id") REFERENCES "progress_checkins"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "availability_rules" ADD CONSTRAINT "availability_rules_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "availability_rules" ADD CONSTRAINT "availability_rules_organization_id_coach_user_id_fkey" FOREIGN KEY ("organization_id", "coach_user_id") REFERENCES "memberships"("organization_id", "user_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_organization_id_client_profile_id_fkey" FOREIGN KEY ("organization_id", "client_profile_id") REFERENCES "client_profiles"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "appointments" ADD CONSTRAINT "appointments_organization_id_coach_user_id_fkey" FOREIGN KEY ("organization_id", "coach_user_id") REFERENCES "memberships"("organization_id", "user_id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "plan_versions" ADD CONSTRAINT "plan_versions_plan_id_fkey" FOREIGN KEY ("plan_id") REFERENCES "plans"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscriptions" ADD CONSTRAINT "subscriptions_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "subscriptions" ADD CONSTRAINT "subscriptions_plan_version_id_fkey" FOREIGN KEY ("plan_version_id") REFERENCES "plan_versions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "payments" ADD CONSTRAINT "payments_subscription_id_fkey" FOREIGN KEY ("subscription_id") REFERENCES "subscriptions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "audit_logs" ADD CONSTRAINT "audit_logs_actor_user_id_fkey" FOREIGN KEY ("actor_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


-- Custom constraints: appointment_constraints.sql
ALTER TABLE "appointments"
ADD CONSTRAINT "appointments_valid_time_range_check"
CHECK ("ends_at" > "starts_at");

-- Custom constraints: availability_constraints.sql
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

-- Custom constraints: payment_constraints.sql
ALTER TABLE "payments"
ADD CONSTRAINT "payments_positive_amount_check"
CHECK ("amount" > 0);

-- Custom constraints: plan_version_constraints.sql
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

-- Custom constraints: program_exercise_constraints.sql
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

-- Custom constraints: set_log_constraints.sql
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

-- Custom constraints: subscription_constraints.sql
CREATE UNIQUE INDEX "subscriptions_one_current_per_organization"
ON "subscriptions" ("organization_id")
WHERE "status" IN (
  'TRIALING',
  'ACTIVE',
  'PAST_DUE',
  'SUSPENDED'
);

-- Custom constraints: training_order_constraints.sql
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

-- Custom constraints: webhook_constraints.sql
ALTER TABLE "webhook_events"
ADD CONSTRAINT "webhook_events_non_negative_attempt_count_check"
CHECK ("attempt_count" >= 0);