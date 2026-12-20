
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
