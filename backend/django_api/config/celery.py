import os
from celery import Celery

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings')

app = Celery('config', task_cls='apps.common.db_context:MadrasaContextTask')
app.config_from_object('django.conf:settings', namespace='CELERY')
app.autodiscover_tasks()
