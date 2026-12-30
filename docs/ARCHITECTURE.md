# Architecture

## Layout

```
backend/django_api/
  config/        settings, urls, celery, firebase
  apps/          one Django app per module
frontend/flutter_app/lib/
  app/ routes/   router and route guards
  core/          configuration, API client, storage
  features/      data (repositories, DTOs) and presentation (screens, widgets)
  localization/  Urdu and English strings
docker/          backend image and database role script
```

## Modules

| Area | Apps |
|---|---|
| Accounts and tenancy | `identity`, `tenants`, `membership`, `verification` |
| People and learning | `students`, `teachers`, `academics`, `attendance`, `examinations` |
| Money | `fees`, `finance`, `subscriptions` |
| Communication | `announcements`, `notifications`, `guardian_comm`, `complaints` |
| Content and discovery | `library`, `portfolio`, `discovery`, `files`, `references` |
| Platform | `admin_ops`, `analytics`, `core_app`, `common` |

## Request flow

The Flutter app calls the REST API with Dio and JWT authentication. Each feature has a repository that
calls the API and a Riverpod provider that feeds its screens. Requests are scoped to one madrasa (tenant)
and, where relevant, a track type. Background work runs through Celery.

## Tenant isolation

Isolation is designed in layers:

1. Access rules declared on each API view (role, permission, module).
2. Queries scoped to the current madrasa.
3. PostgreSQL row level security, with separate database roles:
   `app_user` for requests, `owner_user` for schema changes, `platform_user` for platform-wide work.

## Roles

- Platform: `super_admin`
- Madrasa: `owner_admin`, `academic_manager`, `finance_manager`, `staff_manager`,
  `attendance_marker`, `teacher`, `viewer`
- Also: students / public accounts and teachers looking for work
