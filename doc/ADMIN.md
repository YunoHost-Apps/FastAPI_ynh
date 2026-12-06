To customize the FastAPI app, you have to put your code in `__DATA_DIR__/FastAPIAppFolder/`

You can access this folder via SFTP, with the user `__APP__` and the password set during installation. If you lost this password, you can set a new one from the app's config panel ("User account" section).

Your code must have a `__init__.py` file and the FastAPI object must be named 'app'

After uploading new code, the app must be restarted for the changes to take effect. You can do this either with the "Restart the app" button in the app's config panel, or by modifying the `__DATA_DIR__/.restart` file (for example by running `touch .restart` in the data directory). In that case, systemd automatically restarts the app.
