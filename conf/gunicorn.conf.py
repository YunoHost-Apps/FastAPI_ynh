#!/usr/bin/env python3
"""
Configuration for Gunicorn
"""

import multiprocessing
import os

from uvicorn.workers import UvicornWorker


class RootPathUvicornWorker(UvicornWorker):
    """Uvicorn worker passing the app's public path as ASGI root_path.

    Configuring root_path on the server (instead of on the FastAPI app)
    is the way recommended by FastAPI since 0.146.
    """

    CONFIG_KWARGS = {
        **UvicornWorker.CONFIG_KWARGS,
        'root_path': os.environ.get('UVICORN_ROOT_PATH', ''),
    }


bind = '127.0.0.1:__PORT__'

# https://docs.gunicorn.org/en/latest/settings.html#worker-class
worker_class = RootPathUvicornWorker

# https://docs.gunicorn.org/en/latest/settings.html#workers
workers = multiprocessing.cpu_count() * 2 + 1

# https://docs.gunicorn.org/en/latest/settings.html#logging
loglevel = 'info'

# https://docs.gunicorn.org/en/latest/settings.html#logging
accesslog = '/var/log/__APP__/__APP__.log'
errorlog = '/var/log/__APP__/__APP__.log'

# https://docs.gunicorn.org/en/latest/settings.html#pidfile
pidfile = '__INSTALL_DIR__/gunicorn.pid'
