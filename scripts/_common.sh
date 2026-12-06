#!/bin/bash

#=================================================
# COMMON VARIABLES AND CUSTOM HELPERS
#=================================================

# Transfer the main SSO domain to the App:
ynh_current_host=$(cat /etc/yunohost/current_host)
__YNH_CURRENT_HOST__=${ynh_current_host}

#=================================================
# ARGUMENTS FROM CONFIG PANEL
#=================================================

# 'debug_enabled' -> '__DEBUG_ENABLED__' -> settings.DEBUG
debug_enabled="0" # "1" or "0" string

# 'log_level' -> '__LOG_LEVEL__' -> settings.LOG_LEVEL
log_level="WARNING"

#=================================================
# SET CONSTANTS
#=================================================

# e.g.: point pip cache to: /var/www/$app/.cache/
XDG_CACHE_HOME="$install_dir/.cache/"

myynh_config_add_restart_watcher() {
    ynh_config_add --template="restart.path" --destination="/etc/systemd/system/$app-restart.path"
    ynh_config_add --template="restart.service" --destination="/etc/systemd/system/$app-restart.service"
    systemctl daemon-reload
}

myynh_create_restart_trigger() {
    # The trigger file is owned by the app user so that code deployments
    # over SFTP/SSH (running as $app) are able to modify it.
    touch "$data_dir/.restart"
    chown "$app:$app" "$data_dir/.restart"
}

myynh_setup_python_venv() {
    # Always recreate everything fresh with current python version
    if [ -d "$install_dir/venv" ]; then
        ynh_safe_rm "$install_dir/venv"
    fi

    pushd "$install_dir"
    # Skip pip because of: https://github.com/YunoHost/issues/issues/1960
    ynh_exec_as_app python3 -m venv --without-pip "$install_dir/venv"

    ynh_exec_as_app "$install_dir/venv/bin/python3" -m ensurepip
    # using --no-cache-dir option because user doesn't have permission to write on cache directory (don't know if it's on purpose or not)
    ynh_exec_as_app "$install_dir/venv/bin/pip3" install --no-cache-dir --upgrade wheel pip setuptools

    # The app's own requirements are shipped with the package in install_dir.
    # They must always be installed, even if the requirements_path setting is empty.
    # When restoring a backup that does not contain this file, fall back to
    # the packaged template (available through YNH_APP_BASEDIR).
    local app_requirements="$install_dir/requirements.txt"
    if [ ! -f "$app_requirements" ] && [ -f "${YNH_APP_BASEDIR:-}/conf/requirements.txt" ]; then
        cp "${YNH_APP_BASEDIR}/conf/requirements.txt" "$app_requirements"
        chown "$app:$app" "$app_requirements"
    fi
    if [ -f "$app_requirements" ]; then
        ynh_exec_as_app "$install_dir/venv/bin/pip3" install --no-cache-dir -r "$app_requirements"
    else
        ynh_print_warn "$app_requirements is missing, skipping the app's own requirements"
    fi

    # requirements_path points to the user's custom requirements file, stored
    # in data_dir. Older installs may have a leading slash in this setting.
    local custom_requirements_path="${requirements_path:-}"
    custom_requirements_path="${custom_requirements_path#/}"
    if [ -n "$custom_requirements_path" ] && [ -f "$data_dir/$custom_requirements_path" ]; then
        ynh_exec_as_app "$install_dir/venv/bin/pip3" install --no-cache-dir -r "$data_dir/$custom_requirements_path"
    fi
    popd
}
