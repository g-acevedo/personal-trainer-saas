
# Role-Based Access Control

## 1. Purpose

This document defines the initial authorization model.

Authentication establishes who the user is.

Authorization determines what that user can access and perform.

## 2. Roles

### SUPERADMIN

Platform-level administrator.

Responsibilities:

- Manage organizations.
- Manage subscription plans.
- Review platform subscriptions and payments.
- Suspend and restore organizations.
- Perform authorized platform administration.

Superadmin is not an ordinary organization membership role.

### OWNER

Organization owner.

Responsibilities:

- Manage organization settings.
- Manage clients.
- Create and manage training programs.
- Assign programs.
- Review client progress.
- Manage appointments.
- Manage organization subscription settings.

### CLIENT

Organization-level client.

Responsibilities:

- View their own profile.
- View assigned training programs.
- Record workouts.
- View their own progress.
- View their appointments.
- Manage permitted personal account settings.

## 3. Authorization Rules

- Deny access by default.
- Verify authentication before protected operations.
- Verify organization membership before tenant-scoped operations.
- Verify resource ownership before client operations.
- Never trust organization IDs supplied by the client.
- Enforce authorization on the server.
- Do not rely on hidden UI elements as access control.

## 4. Tenant Isolation

An organization is the tenant boundary.

An OWNER can access only resources belonging to their organization.

A CLIENT can access only their own permitted resources within the relevant organization.

A user belonging to multiple organizations must have their access evaluated separately for each organization.

## 5. Platform Administration

SUPERADMIN privileges are platform-scoped.

Administrative access to sensitive tenant information must be limited to legitimate operational purposes and recorded in audit logs.

## 6. Future Roles

The architecture should allow additional organization roles in the future, such as:

- COACH
- ASSISTANT
- STAFF

These roles are not part of the initial Starter implementation.

## 7. Plan Entitlements

Roles and subscription entitlements are separate concepts.

A user may have permission to perform an action while the organization's subscription plan does not include that feature.

The backend must enforce both authorization and plan entitlements.

Plan checks must be centralized rather than scattered throughout the application.



## Authorization boundaries

Authorization has two distinct scopes.

### Platform authorization

Platform authorization is represented by User.platformRole.

- USER: ordinary platform identity.
- SUPERADMIN: platform-level administrative access.

SUPERADMIN is not an organization membership role.

Platform administration must be implemented separately from tenant authorization. Access to sensitive tenant data must be purpose-limited and audited.

### Organization authorization

Organization authorization is represented by Membership.role and Membership.status.

Roles:
- OWNER: manages the organization and its members.
- STAFF: future role for authorized organization personnel.
- CLIENT: accesses their own client-facing resources.

Membership statuses:
- ACTIVE: may access resources allowed by the assigned role.
- SUSPENDED: access is denied.
- LEFT: access is denied.

### Server-side authorization

The backend must:

1. Authenticate the user.
2. Resolve their membership in the requested organization.
3. Verify that the membership is ACTIVE.
4. Verify that the role permits the operation.
5. Derive organizationId from the verified membership.
6. Scope all tenant-owned database queries by organizationId.

Frontend permissions are for user experience only and are never an authorization boundary.

### Tenant isolation

Every tenant-owned resource must be scoped to an organization.

Where one tenant-owned record references another, use organization-scoped composite foreign keys where applicable.

A record ID alone is never sufficient proof that a user can access that record.

### Membership lifecycle and ownership

- A suspended or departed member cannot access organization resources.
- An organization must be created with an OWNER membership in the same transaction.
- An organization must not lose its last active owner through ordinary membership operations.
- Ownership transfers must be transactional.
- The database enforces at most one non-LEFT OWNER membership per organization.



## Client Management Permissions

### OWNER

- Create client profiles.
- View and update organization clients.
- Archive and restore clients.
- Create and revoke client invitations.
- Review invitation status.
- Manage client relationships within the organization.

### STAFF

Client-management permissions will be controlled by the future staff permission policy. STAFF must not automatically receive unrestricted OWNER privileges.

### CLIENT

- Access only their own client-facing information.
- Cannot view another client's profile.
- Cannot access coach-only notes.
- Cannot manage organization membership or invitations.

### Tenant isolation

Every client-management operation must be scoped to the authorized organization.

The backend must derive organizationId from verified membership context.

Never trust a submitted organizationId or clientProfileId as proof of authorization.

ClientInvitation must reference a ClientProfile belonging to the same organization through a composite database relationship.

Invitation acceptance must verify the authenticated user, invitation email, token hash, pending status, and expiration.

### Plan enforcement

Starter allows 15 ACTIVE client profiles.

INACTIVE and ARCHIVED profiles do not count.

Client creation and restoration must enforce the plan entitlement server-side, with transaction-level protection against concurrent requests.
