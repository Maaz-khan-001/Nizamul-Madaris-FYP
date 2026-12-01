# Madaris Connect

Multi-tenant SaaS platform for madrasas, with Urdu (RTL) and English support.

## Stack

- **Backend** (`backend/django_api`): Django, Django REST Framework, SimpleJWT, PostgreSQL, Redis, Celery (+ beat), ClamAV file scanning.
- **Frontend** (`frontend/flutter_app`): Flutter, Riverpod, Dio, go_router, Freezed, Firebase Cloud Messaging.

## Structure

```
backend/django_api/
  config/            settings (base, development, production, testing), urls, celery
  apps/              one Django app per module
    identity, tenants, membership      accounts, madrasa profiles, roles
    students, teachers, academics      people, classes, subjects, results
    attendance, examinations           attendance sessions, exams and timetables
    fees, finance, subscriptions       fee tracking, income/expense, plans and payments
    announcements, notifications       announcements, events, push/in-app notifications
    complaints, verification           support cases, registration review
    library, portfolio, discovery      documents, student portfolio, public search
    guardian_comm      guardian messaging
    files, references, analytics, admin_ops, core_app, common
frontend/flutter_app/
  lib/
    app/ routes/       router and route guards
    core/              config, API client, endpoints, storage
    features/<name>/   data (repositories, DTOs) and presentation (screens, widgets)
    localization/      English and Urdu strings
    shared/ theme/     common widgets and design tokens
```

## How it fits together

The Flutter app talks to the Django REST API with Dio and JWT authentication. Each feature has a repository
that calls the API and a Riverpod provider that feeds its screens. Requests are scoped to one madrasa
(tenant) and, where relevant, a track type. Background work (notifications, scheduled announcements,
reconciliation) runs through Celery.

## Status

In active development. Several modules are still being completed.

## Configuration

Copy `.env.example` to `.env` and fill in your own values. Flutter run configs are in
`frontend/flutter_app/config/`.

## License

Proprietary, all rights reserved. See [LICENSE](LICENSE). Ref: NM-LTGEF
