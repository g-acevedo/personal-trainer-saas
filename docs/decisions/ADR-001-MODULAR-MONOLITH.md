
# ADR-001: Modular Monolith Architecture

## Status

Accepted

## Context

The Personal Trainer SaaS is being developed as a multi-tenant product.

The initial development team is small, and the product requires several connected domains, including identity, organizations, training, progress, scheduling, and billing.

A distributed architecture would introduce unnecessary operational and development complexity.

## Decision

Use a modular monolith built with Next.js App Router and TypeScript.

The application will be deployed as one application with clearly separated domain modules.

Use one shared PostgreSQL database with logical organization-level tenant isolation.

## Module Responsibilities

- auth: authentication and sessions.
- users: user identity and account management.
- organizations: organization management and membership.
- clients: coach-client management.
- training: exercises and training programs.
- workouts: workout execution and logs.
- progress: client progress.
- scheduling: availability and appointments.
- billing: plans, subscriptions, and payments.
- admin: platform administration.

## Architectural Rules

- Keep business logic within domain services.
- Keep database access within repositories or designated data-access layers.
- Validate inputs on the server.
- Enforce authorization on protected operations.
- Avoid circular module dependencies.
- Share common infrastructure through dedicated libraries.

## Consequences

Benefits:

- Simpler development and deployment.
- Easier debugging.
- Lower infrastructure overhead.
- Clear domain boundaries.
- Ability to scale individual operations through optimization before considering service separation.

Trade-offs:

- Modules share one deployment lifecycle.
- Domain boundaries must be maintained through code organization and review.
- A single application can become difficult to maintain if module dependencies are not controlled.

## Future Evolution

Extract services only when measurable operational or organizational requirements justify doing so.
