
# Database Conventions

## 1. Purpose

This document defines the database conventions for the Personal Trainer SaaS.

All database models, relationships, migrations, and queries must follow these conventions.

## 2. Database technology

- Database: PostgreSQL.
- ORM: Prisma 7.
- Runtime connection: DATABASE_URL.
- Direct database connection for migrations: DIRECT_URL.
- Architecture: Shared PostgreSQL database with logical multi-tenancy.

## 3. Primary keys

All primary keys use UUID.

Convention:

- Prisma field: `id`
- PostgreSQL type: `UUID`
- Prisma default: `@default(uuid())`

Example:

```prisma
model Organization {
  id String @id @default(uuid()) @db.Uuid
}
```

UUIDs avoid exposing sequential database identifiers and support distributed systems if the architecture evolves.

Use UUID consistently for all domain entities.

## 4. Naming conventions

| Element | Convention | Example |
|---|---|---|
| Prisma models | PascalCase, singular | Organization |
| Prisma fields | camelCase | createdAt |
| Database tables | snake_case, plural | organizations |
| Database columns | snake_case | created_at |
| Enums | PascalCase | SubscriptionStatus |
| Enum values | UPPER_SNAKE_CASE | ACTIVE |
| Foreign keys | camelCase in Prisma | organizationId |
| Index names | descriptive | organizations_status_idx |

Use Prisma mapping to keep application naming separate from PostgreSQL naming.

Example:

```prisma
model Organization {
  id        String   @id @default(uuid()) @db.Uuid
  createdAt DateTime @default(now()) @map("created_at") @db.Timestamptz(3)

  @@map("organizations")
}
```

## 5. Timestamps and timezone

All relevant records should include:

- `createdAt`
- `updatedAt`

Convention:

```prisma
createdAt DateTime @default(now()) @map("created_at") @db.Timestamptz(3)
updatedAt DateTime @updatedAt @map("updated_at") @db.Timestamptz(3)
```

Rules:

- Store timestamps using PostgreSQL `TIMESTAMPTZ`.
- Store and exchange timestamps in UTC.
- Use IANA timezone identifiers for organization-specific scheduling.
- Do not store local timezone offsets as a substitute for a timezone identifier.
- Store an organization's timezone separately.

Initial default timezone:

`America/Argentina/Buenos_Aires`

Use the organization's timezone when displaying appointment and schedule times.

## 6. Monetary values

Never use JavaScript floating-point numbers or PostgreSQL FLOAT for financial values.

Use:

- Prisma `Decimal`
- PostgreSQL `DECIMAL(19,4)`
- An explicit ISO 4217 currency code.

Example:

```prisma
amount   Decimal @db.Decimal(19, 4)
currency String  @db.VarChar(3)
```

Examples of currency codes:

- ARS
- USD
- EUR

Rules:

- Every financial amount must have an associated currency.
- Do not assume every amount is ARS.
- Validate currency-specific decimal precision in the application.
- Preserve the amount and currency used in historical payments.
- Do not silently change historical prices when a plan's price changes.

## 7. Enums and statuses

Use PostgreSQL enums for finite, controlled sets of values.

Examples:

- UserRole
- MembershipStatus
- SubscriptionStatus
- AppointmentStatus
- InvitationStatus

Use strings when values are genuinely open-ended or externally defined.

Rules:

- Enum values use UPPER_SNAKE_CASE.
- Avoid using a single generic status enum for unrelated domains.
- Model lifecycle states explicitly.
- Do not use booleans when a record has several meaningful lifecycle states.

## 8. Foreign keys and relationships

Use explicit foreign keys for relational integrity.

Rules:

- Every relationship must have a clear ownership and deletion policy.
- Tenant-owned records must maintain their organization relationship.
- Use composite foreign keys where appropriate to prevent cross-organization references.
- Do not rely exclusively on frontend validation.
- Prefer database constraints for rules that must always hold.

## 9. Indexes and uniqueness

Create indexes based on actual application queries.

Common examples:

- Organization lookup.
- User email lookup.
- Membership lookup by organization and user.
- Client lookup within an organization.
- Active subscription lookup.
- Appointment lookup by coach and date.
- Training assignment lookup by client.

Rules:

- Add unique constraints for genuine business uniqueness requirements.
- Use composite unique constraints when uniqueness is organization-scoped.
- Avoid redundant indexes.
- Review query performance before adding speculative indexes.

## 10. Deletion policies

Do not implement soft deletion globally.

Choose a deletion policy according to the entity's business meaning.

- Use status fields for normal lifecycle changes.
- Use soft deletion when restoration or retention is required.
- Use permanent deletion when legally and operationally appropriate.
- Preserve financial, payment, and audit history according to retention requirements.
- Use restrictive foreign-key behavior where deleting a parent could destroy important history.

Deletion must respect applicable privacy and data-protection requirements.

## 11. Multi-tenancy

An Organization represents a coach's business.

Tenant-owned records must be associated with an `organizationId`.

Rules:

- Every tenant-scoped query must verify organization ownership on the server.
- Never trust an organization ID supplied by the browser without authorization.
- Prevent records from one organization from referencing records owned by another.
- Use composite constraints where appropriate.
- Platform-level records must be explicitly distinguished from tenant-owned records.
- Superadmin access must be authorized and audited.

The initial architecture uses a shared database and shared schema.

PostgreSQL Row-Level Security is not required in the initial implementation. Reassess it separately if the connection and authorization architecture changes.

## 12. Historical records and immutability

Historical records must preserve what actually happened.

Examples:

- ProgramVersion
- WorkoutSession
- Payment
- Subscription billing history
- AuditLog

Rules:

- Assignments must reference an immutable training program version.
- Editing a training program must not silently change an existing assignment's historical version.
- Completed workout sessions must preserve the recorded performance.
- Financial records must preserve their original amount and currency.
- Corrections should be represented explicitly rather than silently rewriting historical facts.

## 13. Referential integrity

The database must protect important relationships.

Rules:

- Use foreign keys.
- Use unique constraints for business invariants.
- Use check constraints where appropriate and supported by the database design.
- Define `onDelete` behavior explicitly for important relationships.
- Avoid orphaned records.
- Avoid cascading deletion through financial and historical records.

## 14. Security

- Never expose database credentials.
- Never commit `.env` files.
- Validate input on the server.
- Authorize every tenant-scoped operation.
- Store invitation tokens as hashes.
- Use private storage and controlled access for sensitive files.
- Audit sensitive administrative operations.


## 15. Identity and tenant conventions

- User is a global identity and does not contain organizationId.
- Organization represents a tenant.
- Membership is the explicit relationship between User and Organization.
- Platform roles and organization roles must remain separate.
- Tenant-owned resources require organizationId.
- Use composite unique constraints and foreign keys to preserve tenant ownership relationships where applicable.
- Never authorize access using a record ID alone.
- Normalize email addresses to lowercase before persistence.
- Invitations are separate records and must not be represented as active memberships.
- Organization creation and owner assignment must be transactional.


## Client and invitation conventions

- ClientProfile is organization-specific and separate from global User identity.
- ClientProfile.userId is nullable.
- A user may have one client profile per organization.
- Client email is not globally unique.
- Invitation tokens must never be stored in plaintext.
- Store a SHA-256 hash of a cryptographically random invitation token.
- Invitation acceptance must be transactional and single-use.
- Invitation expiration is checked server-side.
- Invitations retain historical state and are not deleted after acceptance.
- ACTIVE client profiles count toward plan limits.
- INACTIVE and ARCHIVED profiles do not count.
- Tenant-owned invitation-to-client relationships must use composite foreign keys.
