from django.core.exceptions import ImproperlyConfigured


SUPPORTED_ENVIRONMENTS = frozenset({"development", "testing", "production"})


def resolve_environment(value: str | None) -> str:
    if value is None:
        return "development"
    if value in SUPPORTED_ENVIRONMENTS:
        return value
    supported = ", ".join(sorted(SUPPORTED_ENVIRONMENTS))
    raise ImproperlyConfigured(
        f"Unsupported DJANGO_ENV {value!r}. Expected one of: {supported}."
    )
