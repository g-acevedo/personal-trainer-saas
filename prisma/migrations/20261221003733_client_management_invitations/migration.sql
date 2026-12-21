-- CreateEnum
CREATE TYPE "client_status" AS ENUM ('ACTIVE', 'INACTIVE', 'ARCHIVED');

-- CreateEnum
CREATE TYPE "client_invitation_status" AS ENUM ('PENDING', 'ACCEPTED', 'EXPIRED', 'REVOKED');

-- CreateTable
CREATE TABLE "client_profiles" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "user_id" UUID,
    "first_name" VARCHAR(80) NOT NULL,
    "last_name" VARCHAR(80) NOT NULL,
    "email" VARCHAR(320),
    "phone" VARCHAR(32),
    "notes" TEXT,
    "status" "client_status" NOT NULL DEFAULT 'ACTIVE',
    "archived_at" TIMESTAMPTZ(3),
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updated_at" TIMESTAMPTZ(3) NOT NULL,

    CONSTRAINT "client_profiles_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "client_invitations" (
    "id" UUID NOT NULL,
    "organization_id" UUID NOT NULL,
    "client_profile_id" UUID NOT NULL,
    "email" VARCHAR(320) NOT NULL,
    "token_hash" VARCHAR(64) NOT NULL,
    "status" "client_invitation_status" NOT NULL DEFAULT 'PENDING',
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "accepted_at" TIMESTAMPTZ(3),
    "revoked_at" TIMESTAMPTZ(3),
    "created_by_user_id" UUID NOT NULL,
    "accepted_by_user_id" UUID,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "client_invitations_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "client_profiles_organization_id_status_created_at_idx" ON "client_profiles"("organization_id", "status", "created_at");

-- CreateIndex
CREATE INDEX "client_profiles_organization_id_email_idx" ON "client_profiles"("organization_id", "email");

-- CreateIndex
CREATE UNIQUE INDEX "client_profiles_organization_id_id_key" ON "client_profiles"("organization_id", "id");

-- CreateIndex
CREATE UNIQUE INDEX "client_profiles_organization_id_user_id_key" ON "client_profiles"("organization_id", "user_id");

-- CreateIndex
CREATE UNIQUE INDEX "client_invitations_token_hash_key" ON "client_invitations"("token_hash");

-- CreateIndex
CREATE INDEX "client_invitations_organization_id_client_profile_id_status_idx" ON "client_invitations"("organization_id", "client_profile_id", "status");

-- CreateIndex
CREATE INDEX "client_invitations_organization_id_status_expires_at_idx" ON "client_invitations"("organization_id", "status", "expires_at");

-- CreateIndex
CREATE INDEX "client_invitations_created_by_user_id_idx" ON "client_invitations"("created_by_user_id");

-- CreateIndex
CREATE INDEX "client_invitations_accepted_by_user_id_idx" ON "client_invitations"("accepted_by_user_id");

-- AddForeignKey
ALTER TABLE "client_profiles" ADD CONSTRAINT "client_profiles_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "client_profiles" ADD CONSTRAINT "client_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "client_invitations" ADD CONSTRAINT "client_invitations_organization_id_fkey" FOREIGN KEY ("organization_id") REFERENCES "organizations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "client_invitations" ADD CONSTRAINT "client_invitations_organization_id_client_profile_id_fkey" FOREIGN KEY ("organization_id", "client_profile_id") REFERENCES "client_profiles"("organization_id", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "client_invitations" ADD CONSTRAINT "client_invitations_created_by_user_id_fkey" FOREIGN KEY ("created_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "client_invitations" ADD CONSTRAINT "client_invitations_accepted_by_user_id_fkey" FOREIGN KEY ("accepted_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE UNIQUE INDEX "client_invitations_one_pending_per_client_email"
ON "client_invitations" ("organization_id", "client_profile_id", lower("email"))
WHERE "status" = 'PENDING';