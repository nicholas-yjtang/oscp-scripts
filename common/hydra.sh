#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

run_hydra_generic() {
    if [[ -z $1 ]]; then
        echo "Service not provided to run_hydra_generic"
        return 1
    fi
    local service="$1"
    local target_server=""
    if [[ -z $target_host ]]; then
        echo "Target host not provided, using default host"
        if [[ -z $target_ip ]]; then
            echo "Target IP not provided, using default IP"
            target_server=$ip
        else
            target_server=$target_ip
        fi
    else
        target_server=$target_host
    fi
    if [[ -z $target_port ]]; then
        target_port=80
        echo "Target port not provided, using default port: $target_port"
    fi
    if [[ -z $username ]]; then
        username=usernames.txt
        echo "Username not provided, using default username list: $username"
    fi
    if [[ -z $password ]]; then
        password=passwords.txt
        echo "Password not provided, using default password list: $password"
    fi    
    local hydra_log="hydra_${service}_${target_server}_${target_port}_${username}_${password}"
    if [[ ! -z $target_path ]]; then
        hydra_log+="${target_path}"
    fi
    hydra_log=$(echo "$hydra_log" | sed 's/\//_/g')
    hydra_log+=".log"
    hydra_log="$log_dir/$hydra_log"
    if [[ -f $hydra_log ]]; then
        echo "Hydra log for $target_server:$target_port with username $username and password $password already exists, skipping hydra"
        return 0
    fi
    local hydra_user_option=""
    if [[ -f $username ]]; then
        hydra_user_option="-L $username"
    else
        hydra_user_option="-l $username"
    fi
    local hydra_password_option=""
    if [[ -f $password ]]; then
        hydra_password_option="-P $password"
    else
        hydra_password_option="-p $password"
    fi
    local service_params=""
    if [[ -z "$target_service_params" ]]; then
        service_params=""
    else
        service_params=":$target_service_params"
    fi
    if [[ -z $hydra_continue_on_success ]] || [[ "$hydra_continue_on_success" == "false" ]]; then
        hydra_additional_params+=" -f"
    fi
    local hydra_cmd="hydra $hydra_user_option $hydra_password_option -V -o \"$hydra_log\" \"$service://$target_server:$target_port${target_path}${service_params}\" $hydra_additional_params"
    echo $hydra_cmd
    eval $hydra_cmd

}

run_hydra_basic() {
    if [[ -z $target_port ]]; then
        target_port=80
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "http-get"
}

run_hydra_ssh() {
    if [[ -z $target_port ]]; then
        target_port=22
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "ssh"
}

run_hydra_ftp() {
    if [[ -z $target_port ]]; then
        target_port=21
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "ftp"
}

run_hydra_smb() {
    if [[ -z $target_port ]]; then
        target_port=139
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "smb"
}

run_hydra_mysql() {
    if [[ -z $target_port ]]; then
        target_port=3306
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "mysql"
}

run_hydra_imap() {
    if [[ -z $target_port ]]; then
        target_port=143
        echo "Target port not provided, using default port: $target_port"
    fi
    run_hydra_generic "imap"
}

set_default_hydra_post_params() {
    if [[ -z $target_path ]]; then
        target_path="/login"
        echo "Target path not provided, using default path: $target_path"
    else
        if [[ $target_path != "/"* ]]; then
            target_path="/$target_path"
        fi
    fi
    if [[ -z $hydra_username_field ]]; then
        hydra_username_field="username"
        echo "Hydra username field not provided, using default field: $hydra_username_field"
    fi
    if [[ -z $hydra_password_field ]]; then
        hydra_password_field="password"
        echo "Hydra password field not provided, using default field: $hydra_password_field"
    fi
    if [[ -z $hydra_error_string ]]; then
        hydra_error_string="Invalid username or password"
        echo "Hydra error string not provided, using default error string: $hydra_error_string"
    fi
    if [[ ! -z $hydra_additional_post_params ]]; then
        echo "Going to insert hydra additional post params $hydra_additional_post_params"
        if [[ $hydra_additional_post_params != "&"* ]]; then
            hydra_additional_post_params="&$hydra_additional_post_params"
        fi
    fi
    if [[ ! -z $hydra_optional_params ]]; then
        echo "Going to insert hydra optional params $hydra_optional_params"
        if [[ $hydra_optional_params != ":"* ]]; then
            hydra_optional_params=":$hydra_optional_params"
        fi
    fi 
    target_service_params="$hydra_username_field=^USER^&$hydra_password_field=^PASS^$hydra_additional_post_params$hydra_optional_params:$hydra_error_string"
    
}

set_use_csrf_token() {
    if [[ ! -z "$uses_csrf_token" ]] && [[ "$uses_csrf_token" == "true" ]]; then
        if [[ -z $target_path ]]; then
            echo "Target path is missing. Please provide the target_path"
            return 1
        fi
        if [[ -z $target_form ]]; then
            echo "target form is missing"
            return 1
        fi
        local login_url="http://$ip:$target_port/$target_path"
        echo "Using the login_url=$login_url"
        hydra_additional_post_params=$(get_post_hidden_inputs "$login_url" "$target_form")
        if [[ -z "$hydra_additional_post_params" ]]; then
            echo "Unable to get any hidden inputs."
            return 1
        fi
        hydra_optional_params="H=Cookie: $(cat $cookie_jar | grep $ip | awk '{print $6 "=" $7}')"
        echo "Using hydra_optional_params=$hydra_optional_params"
    fi
}

run_hydra_http_post_form() {
    if [[ -z $target_port ]]; then
        target_port=80
        echo "Target port not provided, using default port: $target_port"
    fi
    set_use_csrf_token
    set_default_hydra_post_params
    run_hydra_generic "http-post-form"
}

run_hydra_https_post_form() {
    if [[ -z $target_port ]]; then
        target_port=443
        echo "Target port not provided, using default port: $target_port"
    fi
    set_use_csrf_token
    set_default_hydra_post_params
    run_hydra_generic "https-post-form"
}