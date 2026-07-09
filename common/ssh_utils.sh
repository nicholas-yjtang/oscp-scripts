#!/bin/bash
run_scp() {
    if [[ -z "$username" || -z "$password" || -z "$ip" ]]; then
        echo "username, password, or ip address is not set."
        return 1
    fi
    if [[ -z "$trail_log" ]]; then
        trail_log="trail.log"
    fi
    if [[ -z "$ssh_target" ]]; then
        echo "SSH target is not set, using default $ip"
        ssh_target="$ip"        
    fi
    if [[ -z "$target_file" ]]; then
        echo "Target file is not set."
        return 1
    fi
    sshpass -p $password scp -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no "$target_file" $username@$ssh_target:/home/$username/ 2>/dev/null | tee >(remove_color_to_log >> $log_dir/ssh_trail_$ssh_target.log)
}

run_ssh() {
    if [[ -z "$username" || -z "$password" ]]; then
        echo "username, password, or ip address is not set."
        return 
    fi
    if [[ -z "$ssh_target" ]]; then
        echo "SSH target is not set, using default $ip"
        ssh_target="$ip"        
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$trail_log" ]]; then
        trail_log="trail.log"
    fi
    if [[ -z "$ssh_options" ]]; then
        echo "No additional ssh options set"
    fi
    local command="$1"
    if [[ -z "$command" ]]; then
        if pgrep -f "ssh .*$username@$ssh_target" > /dev/null; then
            echo "SSH session is already active"
            return 0
        fi
    fi
    # instead of using proxy chains, we will use ProxyCommand
    if [[ ! -z "$use_proxychain" ]] && [[ "$use_proxychain" == "true" ]]; then
        if [[ -z "$proxy_target" ]] || [[ -z "$proxy_port" ]]; then
            echo "The proxy target and port must be set for proxy to work"
            return 1
        fi
        ssh_options="-o ProxyCommand=\"ncat --proxy-type socks5 --proxy $proxy_target:$proxy_port %h %p\" $ssh_options"
        echo "ssh_options=$ssh_options"
    fi
    local ssh_command="sshpass -p \"$password\" ssh $ssh_options -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -o PreferredAuthentications=password -o PubkeyAuthentication=no '$username'@$ssh_target -p $ssh_port"
    if [[ -z "$command" ]]; then
        echo "$ssh_command"
        eval "$ssh_command" | tee >(remove_color_to_log >> "$log_dir/ssh_trail_$ssh_target.log")
    else
        echo "$ssh_command \"$command\""
        eval "$ssh_command" '$command' | tee >(remove_color_to_log >> "$log_dir/ssh_trail_$ssh_target.log")
    fi
}

run_ssh_identity() {
    
    if [[ -z "$username" || -z "$identity" ]]; then
        echo "username,or identity is not set."
        return 
    fi
    if [[ -z "$ssh_target" ]]; then
        echo "SSH target is not set, using default $ip"
        ssh_target="$ip"        
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$trail_log" ]]; then
        trail_log="trail.log"
    fi

    local command="$1"
    if [[ -z "$command" ]]; then
        if pgrep -f "ssh .*$username@$ssh_target" > /dev/null; then
            echo "SSH session is already active"
            return 0
        fi
    fi

    # instead of using proxy chains, we will use ProxyCommand
    if [[ ! -z "$use_proxychain" ]] && [[ "$use_proxychain" == "true" ]]; then
        if [[ -z "$proxy_target" ]] || [[ -z "$proxy_port" ]]; then
            echo "The proxy target and port must be set for proxy to work"
            return 1
        fi
        ssh_options="-o ProxyCommand=\"ncat --proxy-type socks5 --proxy $proxy_target:$proxy_port  %h %p\" $ssh_options"
    fi
    local ssh_command="ssh -v -i $identity $ssh_options -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no $username@$ssh_target -p $ssh_port"
    echo "$ssh_command"
    if [[ -z "$command" ]]; then
        echo "$ssh_command"
        eval "$ssh_command" | tee >(remove_color_to_log >> "$log_dir/ssh_trail_$ssh_target.log")
    else
        echo "$ssh_command \"$command\""
        eval "$ssh_command" '$command' | tee >(remove_color_to_log >> "$log_dir/ssh_trail_$ssh_target.log")
    fi

}

get_ssh_command() {
    local ssh_target="$1"
    local ssh_username="$2"
    local ssh_port="$3"
    if [[ ! -z "$ssh_port" ]]; then
        ssh_port="-p $ssh_port"
    else
        ssh_port=""
    fi
    echo "ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no $ssh_username@$ssh_target $ssh_port"
}

get_ssh_local_port_forwarding() {
    if [[ -z "$ssh_target" ]]; then
        echo "ssh_target is not set."
        return
    fi
    if [[ -z "$ssh_username" ]]; then
        echo "ssh_username is not set."
        return
    fi
    if [[ -z "$remote_ip" || -z "$remote_port" ]]; then
        echo "Remote IP, or Remote Port is not set."
        return
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=0.0.0.0
    fi    
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi    
    if [[ ! -z "$ssh_password" ]]; then
        echo "sshpass -p $ssh_password ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -L $local_ip:$local_port:$remote_ip:$remote_port $ssh_username@$ssh_target -p $ssh_port &"
    elif [[ ! -z "$identity" ]]; then
        echo "ssh -i $identity -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -L $local_ip:$local_port:$remote_ip:$remote_port $ssh_username@$ssh_target -p $ssh_port"
    else
        echo "ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -L $local_ip:$local_port:$remote_ip:$remote_port $ssh_username@$ssh_target -p $ssh_port"
    fi     
}

get_ssh_local_port_dynamic() {
    if [[ -z "$ssh_target" ]]; then
        echo "ssh_target is not set."
        return
    fi
    if [[ -z "$ssh_username" ]]; then
        echo "ssh_username is not set."
        return
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=0.0.0.0
    fi    
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi  
    if [[ ! -z "$ssh_password" ]]; then
        echo "sshpass -p $ssh_password ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -D $local_ip:$local_port $ssh_username@$ssh_target -p $ssh_port &"
    else
        echo "ssh -v -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -D $local_ip:$local_port $ssh_username@$ssh_target -p $ssh_port"
    fi         

}

get_ssh_remote_port_forwarding() {
    if [[ -z "$ssh_target" ]]; then
        ssh_target=$(get_host_ip)        
    fi
    if [[ -z "$ssh_username" ]]; then
        ssh_username=offsec        
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=0.0.0.0
    fi
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi
    if [[ -z "$remote_ip" || -z "$remote_port" ]]; then
        echo "Remote IP, or Remote Port is not set."
        return
    fi
    echo "ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -R $local_ip:$local_port:$remote_ip:$remote_port  $ssh_username@$ssh_target -p $ssh_port"
}

get_ssh_remote_port_dynamic() {
    if [[ -z "$ssh_target" ]]; then
        ssh_target=$(get_host_ip)        
    fi
    if [[ -z "$ssh_username" ]]; then
        ssh_username=offsec        
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=127.0.0.1
    fi
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi
    echo "ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no -N -R $local_ip:$local_port  $ssh_username@$ssh_target -p $ssh_port"
}

get_ssh_remote_port_forwarding_plink() {
   if [[ -z "$ssh_target" ]]; then
        ssh_target=$(get_host_ip)        
    fi
    if [[ -z "$ssh_username" ]]; then
        ssh_username=offsec        
    fi
    if [[ -z "$ssh_password" ]]; then
        ssh_password="offsec"        
    fi
    if [[ -z "$ssh_port" ]]; then
        ssh_port=22  # Default SSH port
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=127.0.0.1
    fi
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi
    if [[ -z "$remote_ip" || -z "$remote_port" ]]; then
        echo "Remote IP, or Remote Port is not set."
        return
    fi
    echo "cmd /c echo y | .\plink.exe -ssh -l $ssh_username -pw $ssh_password -R $local_ip:$local_port:$remote_ip:$remote_port $ssh_target"

}

get_netsh_command() {
    if [[ -z "$remote_ip" || -z "$remote_port" ]]; then
        echo "Remote IP, or Remote Port is not set."
        return
    fi
    if [[ -z "$local_port" ]]; then
        local_port=4443
    fi
    if [[ -z "$local_ip" ]]; then
        local_ip=127.0.0.1
    fi
    echo "netsh interface portproxy set v4tov4 listenport=$local_port listenaddress=$local_ip connectport=$remote_port connectaddress=$remote_ip"
    echo "netsh advfirewall firewall add rule name=\"port_forward_ssh_$local_port\" dir=in action=allow protocol=TCP localip=$local_ip localport=$local_port"
    echo "netsh advfirewall firewall delete rule name=\"port_forward_ssh_$local_port\""
    echo "netsh interface portproxy delete v4tov4 listenport=$local_port listenaddress=$local_ip"

}

create_ssh_keys() {
    if [[ -f "id_ed25519" ]]; then
        echo "SSH key id_ed25519 already exists, skipping generation."
        return
    fi
    ssh-keygen -t ed25519 -f id_ed25519 -N "" 
    cat id_ed25519.pub > authorized_keys
    chmod 600 authorized_keys

}

remove_openssh_passphrase() {
    if [[ -z "$identity" ]]; then
        echo "Identity file must be set before removing passphrase."
        return 1
    fi
    if [[ ! -f "$identity" ]]; then
        echo "Identity file $identity does not exist."
        return 1
    fi
    if [[ -z $passphrase ]]; then
        echo "Passphrase must be set before removing passphrase."
        return 1
    fi
    ssh-keygen -p -f "$identity" -P $passphrase -N ""
}