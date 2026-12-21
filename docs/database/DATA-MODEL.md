
# Database Data Model

## 1. Purpose

This document describes the logical database model for the Personal Trainer SaaS.

It defines the main entities, their responsibilities, and their relationships.

Detailed implementation must follow DATABASE-CONVENTIONS.md.

## 2. Core Architecture

The database uses a shared PostgreSQL database and schema.

Organization represents the tenant boundary.

Tenant-owned entities must be associated with an organization.

User identity is separate from organization-specific profiles.

## 3. Identity and Access


## Identity and Multi-tenancy

### User

Represents a globally unique platform identity.

- One user can belong to multiple organizations.
- Email is globally unique.
- Platform-level authorization is represented by `platformRole`.
- User identity is independent of organization membership.
- Authentication credentials and provider identities are outside the scope of this database milestone.

### Organization

Represents a tenant and an independent coaching business.

- Each organization has a unique slug.
- Each organization has an IANA timezone.
- Organization ownership is represented through a Membership with the OWNER role.
- Organization records are archived rather than casually deleted.

### Membership

Connects a User to an Organization.

- A membership belongs to exactly one user and one organization.
- A user can have memberships in multiple organizations.
- A user can have only one membership per organization.
- Membership stores the user's organization-level role and status.
- Membership is created when the relationship is established, not when an invitation is sent.

### Roles

Platform roles:
- USER
- SUPERADMIN

Organization roles:
- OWNER
- STAFF
- CLIENT

Platform roles and organization roles are separate authorization boundaries.

### Membership lifecycle

- ACTIVE: membership is currently authorized, subject to role permissions.
- SUSPENDED: membership exists but cannot access the organization.
- LEFT: membership has ended and must not authorize access.

Invitations are separate from memberships and will be implemented with the invitation workflow.

### Ownership

An organization has one current owner.

PostgreSQL enforces at most one non-LEFT OWNER membership per organization using a partial unique index.

Organization creation must create the organization and its initial owner membership in one transaction.

Ownership transfer must update the old and new owner memberships in one transaction.

The database index does not independently guarantee that every organization always has an owner. The application enforces that invariant.

### Tenant ownership

Every tenant-owned domain resource must contain a required organizationId.

Future tenant-owned parent-child relationships should use composite foreign keys containing organizationId and the referenced record ID, where applicable.

This prevents a child belonging to one organization from referencing a parent belonging to another organization.

## 4. Coach and Client Management

### CoachProfile
Stores coach-specific professional information.

### ClientProfile
Represents a client within an organization.

A User may have client profiles in multiple organizations.

A client profile may exist before the client creates an account.

## 5. Exercises and Training

### Exercise
Represents an exercise available in the platform.

Exercises may be global or organization-specific.

### TrainingProgram
Represents a coach-created training program.

### ProgramVersion
Represents an immutable version of a training program.

### ProgramWorkout
Represents a workout within a program version.

### ProgramExercise
Represents an exercise and its prescription within a workout.

### ProgramAssignment
Connects a client to a specific program version.

Assignments must preserve the version originally assigned.

## 6. Workout Execution

### WorkoutSession
Represents a client's execution of a planned workout.

### ExerciseLog
Records the execution of an exercise during a workout session.

### SetLog
Records individual sets, including repetitions, weight, and other applicable performance data.

Completed workout history must be preserved.

## 7. Progress Tracking

### Measurement
Stores measurable client progress data.

### ProgressCheckin
Represents a dated progress review.

Progress data must be scoped to the appropriate organization and client.

Future progress photos require private storage and controlled access.

## 8. Scheduling

### AvailabilityRule
Defines a coach's recurring availability.

### Appointment
Represents a scheduled coaching session.

Appointments support online and in-person modalities.

Store appointment instants in UTC. Organization timezone determines local presentation and scheduling rules.

## 9. Billing and Subscriptions

### Plan
Represents a subscription tier such as Starter, Pro, or Premium.

### PlanVersion
Preserves the features, limits, and pricing applicable to a particular plan version.

### Subscription
Represents an organization's subscription to the SaaS.

### Payment
Records financial transactions associated with SaaS billing.

### WebhookEvent
Stores incoming payment-provider events for idempotent processing.

Coach-to-client payments are a separate future business domain and must not be confused with SaaS subscription billing.

## 10. Audit and Administration

### AuditLog
Records sensitive operations and administrative actions.

Platform administration is separate from organization membership.

Superadmin access to sensitive tenant data must be purpose-limited and audited.

## 11. Important Relationships

- User can have multiple Membership records.
- Organization can have multiple Membership records.
- Organization can have multiple ClientProfile records.
- User may be associated with multiple ClientProfile records.
- CoachProfile belongs to an appropriate user and organization context.
- TrainingProgram has multiple ProgramVersion records.
- ProgramVersion contains multiple ProgramWorkout records.
- ProgramWorkout contains multiple ProgramExercise records.
- ProgramAssignment references one specific ProgramVersion and one client.
- WorkoutSession belongs to a client and records an executed workout.
- ExerciseLog belongs to a WorkoutSession.
- SetLog belongs to an ExerciseLog.
- Organization has subscription history.
- Payment records preserve their original monetary values.

## 12. Data Integrity

- Tenant-owned relationships must not cross organization boundaries.
- Historical training versions must remain immutable.
- Completed workout sessions must preserve recorded performance.
- Financial records must preserve original amounts and currencies.
- Deletion policies must be defined per entity.
- Referential integrity must be enforced through database constraints wherever appropriate.

## 13. Implementation Scope

The data model will be implemented progressively.

The first implementation milestone will cover identity, organizations, memberships, invitations, and coach/client management.

Training, workouts, progress, scheduling, billing, and administration will follow in their respective milestones.


## Client Management

### ClientProfile

Represents an organization-specific coaching relationship.

- Every profile belongs to exactly one organization.
- A profile may exist without a registered User.
- userId is nullable and links the profile to a global User after invitation acceptance.
- The same User may have separate client profiles in different organizations.
- A User may have only one client profile per organization.
- Client profiles are retained historically rather than deleted when coaching ends.
- Tenant ownership is enforced through organizationId.

### Client lifecycle

- ACTIVE: currently coached and counted toward plan limits.
- INACTIVE: not currently coached and not counted toward active-client limits.
- ARCHIVED: historical record and not counted toward active-client limits.

Restoring an archived profile requires checking available plan capacity.

### Starter client limit

Starter allows up to 15 ACTIVE client profiles per organization.

Only ACTIVE profiles count.

The limit must be enforced server-side within a transaction to prevent concurrent requests from exceeding the entitlement.

Plan limits must eventually be resolved through centralized billing entitlements.

## Client Invitations

### ClientInvitation

Represents a secure invitation associated with one organization and one client profile.

- Invitations retain the destination email as a historical snapshot.
- Invitation tokens are cryptographically random.
- Only a SHA-256 hash of the token is stored.
- Tokens are single-use and expire after a defined period.
- Invitations are revocable.
- Multiple historical invitations may exist for one client.
- Only one pending invitation per client and normalized email is allowed.

### Invitation lifecycle

- PENDING
- ACCEPTED
- EXPIRED
- REVOKED

Acceptance must verify token validity, expiration, authenticated identity, and invitation status.

Acceptance and profile association must occur transactionally.

Repeated acceptance by the same authenticated user should return the existing successful result without repeating state changes.

