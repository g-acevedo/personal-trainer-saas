
# System Architecture Overview

## 1. Product

Personal Trainer SaaS is a multi-tenant platform that allows personal trainers to manage clients, training programs, workouts, progress, and appointments.

Coaches subscribe to the platform. Their clients receive access through invitations.

## 2. Technology Stack

- Framework: Next.js App Router
- Language: TypeScript
- UI: React and Tailwind CSS
- ORM: Prisma 7
- Database: PostgreSQL hosted on Neon
- Package manager: pnpm
- Runtime database adapter: Prisma PostgreSQL driver adapter

## 3. Application Architecture

The application follows a modular monolith architecture.

One Next.js application contains separate domain modules.

Each module owns its business logic and data-access responsibilities.

Initial modules:

- auth
- users
- organizations
- clients
- training
- workouts
- progress
- scheduling
- billing
- admin

Modules must not directly depend on unrelated module internals.

Shared infrastructure belongs in dedicated shared libraries.

## 4. Database Architecture

The application uses:

- One PostgreSQL database.
- One shared database schema.
- Logical tenant separation through organizations.
- UUID primary keys.
- Explicit foreign keys and constraints.

There are no separate databases per coach.

## 5. Multi-Tenancy

An Organization represents a coach's business.

Tenant-owned records must include organization ownership.

Every tenant-scoped operation must verify the authenticated user's membership and permissions on the server.

Cross-organization references must be prevented through authorization and database constraints where appropriate.

Platform-level entities must be explicitly distinguished from organization-owned entities.

## 6. Database Connections

Two connection strings are used:

- DATABASE_URL: pooled runtime connection.
- DIRECT_URL: direct connection for Prisma CLI operations and migrations.

Database credentials must never be exposed to the client or committed to source control.

## 7. Application Layers

Each domain should separate responsibilities:

- Validation: validates incoming data.
- Service: implements business rules.
- Repository: handles database access.
- Permissions: verifies authorization.
- Types: defines domain types.

Routes and server actions should orchestrate these layers rather than contain complex business logic.

## 8. Security

- Authentication must be enforced server-side.
- Authorization must be checked on every protected operation.
- Organization ownership must be verified.
- Invitation tokens must be random, hashed at rest, single-use, and expire.
- Sensitive files must use private storage and controlled access.
- Sensitive administrative actions must be audited.
- Database credentials must remain server-side.

## 9. Scalability Strategy

Start with a modular monolith.

Optimize based on actual requirements and measured bottlenecks.

Do not introduce microservices, distributed infrastructure, or additional databases without a demonstrated need.

## 10. Architecture Evolution

Future capabilities may include:

- Additional organization staff roles.
- Advanced subscription plans.
- Automated billing.
- Online coaching features.
- Additional integrations.
- More advanced reporting.

New capabilities should extend existing modules without compromising tenant isolation.
