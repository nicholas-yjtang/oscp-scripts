#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

# WinRM runs on 5985 by default
run_evil_winrm() {

    if [[ -z "$target_ip" ]]; then
        echo "Target IP is not set. Please set it before running"
        return 1        
    fi
    local username_option=""
    if [[ -z "$username" ]] && [[ -z "$KRB5CCNAME" ]]; then
        echo "Username is not set. Please set it before running"
        return 1        
    fi
    if [[ ! -z "$KRB5CCNAME" ]]; then
        if [[ -z $domain ]] && [[ -z $domain_fqdn ]]; then
            echo "Domain is not set. Please set it before running"
            return 1
        fi
        if [[ -z "$domain" ]]; then
            domain="$domain_fqdn"
        fi
    fi
    local domain_option
    if [[ ! -z "$domain" ]]; then
        domain_option="$domain\\"
    fi
    username_option="-u ${domain_option}$username"
    local prepend_variables=""
    local password_option=""
    local servicename=""
    if [[ -z "$password" ]] || [[ $password == "''" ]]; then
        echo "Password is not set. Ensure you are passing hashes"        
        if [[ -z "$ntlm_hash" ]] ; then
            echo "NTLM hash is not set. Ensure you are using kerberos ticket"
            if [[ -z "$KRB5CCNAME" ]]; then
                echo "Kerberos ticket is not set. Please set KRB5CCNAME before running"
                return 1
            else
                password_option="-r $domain"
                prepend_variables="KRB5CCNAME=$KRB5CCNAME "
                username_option=""
                servicename=$(klist $KRB5CCNAME | grep -oP "\K[^ ]+(?=/$target_ip)")
                echo "Using service name: $servicename"
                if [[ ! -z "$servicename" ]]; then
                    password_option+=" --spn $servicename"
                fi
            fi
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
    local test_string=$(echo "$username_option" | sed -E 's/\$//g')
    if [[ -z "$username" ]] && [[ ! -z "$KRB5CCNAME" ]]; then
        test_string="$password_option"
    fi
    if pgrep -f "evil-winrm -i $target_ip .*$test_string"; then
        echo "Evil-WinRM is already running for target $target_ip"
        return 0
    fi
    local command="${proxychain_command}${prepend_variables}evil-winrm -i $target_ip $username_option $password_option"
    echo "Running command: $command"
    eval "$command" | tee >(remove_color_to_log >> $log_dir/evil_winrm_${target_ip}.log)

}   