from django.core.checks import register


@register()
def check_sms_provider_configuration(app_configs, **kwargs):
    return None
