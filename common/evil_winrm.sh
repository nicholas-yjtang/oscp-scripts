#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

# WinRM runs on 5985 by default
run_evil_winrm() {

    if [[ -z "$target_ip" ]]; then
        echo "Target IP is not set. Please set it before running"
        return 1        
    fi
    local username_option=""
    if [[ -z "$username" ]]; then
        echo "Username is not set. Please set it before running"
        return 1        
    fi
    username_option="-u $username"
    local password_option=""
    if [[ -z "$password" ]] || [[ $password == "''" ]]; then
        echo "Password is not set. Ensure you are passing hashes"        
        if [[ -z "$ntlm_hash" ]]; then
            echo "NTLM hash is not set. Please set it before running"
            return 1
        else
            password_option="-H ${ntlm_hash^^}"
        fi  
    else
        password_option="-p '$password'"        
    fi
    if [[ ! -z "$use_proxychain" ]] && [[ "$use_proxychain" == "true" ]]; then
        proxychain_command="proxychains -q "
        echo "Running evil-winrm with proxychains"
    else
        proxychain_command=""

    fi
    echo "Checking if Evil-WinRM is already running for target $target_ip with username $username"
    local test_username=$(echo "$username_option" | sed -E 's/\$//g')
    if pgrep -f "evil-winrm -i $target_ip $test_username"; then
        echo "Evil-WinRM is already running for target $target_ip"
        return 0
    fi
    echo ${proxychain_command}evil-winrm -i "$target_ip" "$username_option" "$password_option"
    eval ${proxychain_command}evil-winrm -i "$target_ip" "$username_option" "$password_option" | tee >(remove_color_to_log >> $log_dir/evil_winrm_${target_ip}.log)

}   