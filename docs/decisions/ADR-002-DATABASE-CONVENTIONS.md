
# ADR-002: Database Conventions

## Status

Accepted

## Context

The Personal Trainer SaaS requires a consistent database architecture that supports:

- Multiple coaching organizations.
- Coaches and their clients.
- Training programs and workout history.
- Scheduling and appointments.
- Subscription billing.
- Future product expansion.

The database must preserve tenant isolation, historical integrity, and financial accuracy.

## Decisions

### 1. Primary keys

Use UUID primary keys consistently across domain entities.

### 2. Naming

Use PascalCase singular Prisma models, camelCase Prisma fields, and snake_case PostgreSQL tables and columns.

### 3. Timestamps

Use PostgreSQL TIMESTAMPTZ for timestamps and UTC for storage and exchange.

Organizations store an IANA timezone identifier for local scheduling.

### 4. Monetary values

Use PostgreSQL DECIMAL(19,4) and an explicit ISO 4217 currency code.

### 5. Status management

Use domain-specific enums for finite lifecycle states.

### 6. Relationships

Use explicit foreign keys, unique constraints, and composite constraints where appropriate.

### 7. Indexing

Create indexes according to actual query patterns and business requirements.

### 8. Deletion

Do not apply soft deletion globally. Define deletion behavior according to the entity's business purpose and retention requirements.

### 9. Multi-tenancy

Use a shared PostgreSQL database and schema.

Organization-owned records must be scoped to their organization and protected by server-side authorization.

### 10. Historical integrity

Preserve immutable training versions, completed workout history, financial records, and audit history.

## Consequences

Positive:

- Consistent database design.
- Better tenant isolation.
- Reliable financial calculations.
- Preserved historical information.
- Easier maintenance and future expansion.

Trade-offs:

- Composite constraints require careful Prisma modeling.
- UUIDs are larger than integer identifiers.
- Historical records require explicit lifecycle and retention policies.
- Tenant authorization must be implemented consistently in backend services.

## Implementation

These conventions will be applied progressively as domain models are implemented.

No domain model implementation is included in this decision.
