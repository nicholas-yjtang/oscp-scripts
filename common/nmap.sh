#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")
# shellcheck source=~/oscp/scripts/common/pivot.sh
source $SCRIPTDIR/pivot.sh

nmap_tcp() {
    echo "Running TCP nmap scan..."
    local target_ip=$1
    local additional_nmap_args=$2

    if [[ -z "$target_ip" ]]; then
        target_ip=$ip
    fi
    echo "Target IP: $target_ip"
    if [[ -z "$target_ip" ]]; then
        echo "IP address must be set before running nmap."
        return 1
    fi
    local nmap_tcp_log="nmap_tcp_$target_ip.log"    
    if [[ ! -z "$additional_nmap_args" ]]; then
        nmap_tcp_log="${nmap_tcp_log%.log}_$additional_nmap_args.log"
    fi
    if [[ -d "$log_dir" ]]; then
        nmap_tcp_log="$log_dir/$nmap_tcp_log"
    fi
    if [[ -f "$nmap_tcp_log" ]]; then
        echo "$nmap_tcp_log already exists, skipping nmap scan."
        return
    fi
    local proxy_option=""
    if [[ ! -z "$proxy_target" ]] && [[ ! -z "$proxy_port" ]] && [[ -z "$proxy_type" ]]; then
        proxy_option="--proxies $proxy_type://$proxy_target:$proxy_port"
    fi
    local nmap_command="nmap -sC -sV -vv $additional_nmap_args -oN $nmap_tcp_log $proxy_option $target_ip"
    echo $nmap_command
    eval $nmap_command
    nmap_command="nmap -sVC -p- -v -T4 -sT --open $target_ip $additional_nmap_args -oN $nmap_tcp_log $proxy_option --append-output"
    echo $nmap_command
    eval $nmap_command
}

nmap_tcp_proxychains() {
    if [[ ! -z $1 ]]; then
        target_ip=$1
    fi
    if [[ -z "$target_ip" ]]; then
        echo "IP address must be set before running nmap."
        return 1
    fi
    if [[ -z "$proxy_target" ]]; then
        echo "Proxy target must be set before running nmap with proxychains."
        return 1
    fi
    if [[ -z "$proxy_port" ]]; then
        echo "Proxy port must be set before running nmap with proxychains."
        return 1
    fi
    local additional_nmap_args=$2    
    if [[ -z "$additional_nmap_args" ]]; then
        additional_nmap_args="--top-ports 100"
    fi
    local nmap_tcp_log="nmap_tcp_proxy_$target_ip.log"
    if [[ ! -z "$additional_nmap_args" ]]; then
        nmap_tcp_log="${nmap_tcp_log%.log}_$additional_nmap_args.log"
    fi
    if [[ -d "$log_dir" ]]; then
        nmap_tcp_log="$log_dir/$nmap_tcp_log"
    fi
    if [[ -f "$nmap_tcp_log" ]]; then
        echo "$nmap_tcp_log already exists, skipping nmap scan."
        return
    fi
    proxy_available=$(nc -n -zv -w 1 $proxy_target $proxy_port 2>&1 | grep -c "open")
    if [[ "$proxy_available" -eq 0 ]]; then
        echo "Proxy at $proxy_target:$proxy_port is not available, please check your proxy is up."
        return 1
    fi
    echo "Running nmap with proxychains..."
    local nmap_command="proxychains -q nmap -v --open -sT -Pn $additional_nmap_args -oN \"$nmap_tcp_log\" $target_ip"
    echo "$nmap_command"
    eval $nmap_command

}

nmap_http() {

    echo "Running HTTP nmap scan..."
    local target_ip=$1
    local additional_nmap_args=$2

    if [[ -z "$target_ip" ]]; then
        target_ip=$ip        
    fi
    echo "Target IP: $target_ip"
    if [[ -z "$target_ip" ]]; then
        echo "IP address must be set before running nmap."
        return 1
    fi
    local nmap_http_log="nmap_http_$target_ip.log"    
    if [[ ! -z "$additional_nmap_args" ]]; then
        nmap_http_log="${nmap_http_log%.log}_$additional_nmap_args.log"
    fi
    if [[ -d "$log_dir" ]]; then
        nmap_http_log="$log_dir/$nmap_http_log"
    fi
    if [[ -f "$nmap_http_log" ]]; then
        echo "$nmap_http_log already exists, skipping nmap scan."
        return
    fi
    local proxy_option=""
    if [[ ! -z "$proxy_target" ]] && [[ ! -z "$proxy_port" ]] && [[ -z "$proxy_type" ]]; then
        proxy_option="--proxies $proxy_type://$proxy_target:$proxy_port"
    fi
    local nmap_command="nmap -sVC -p 80,443 -v -T4 -sT --open $target_ip $additional_nmap_args -oN $nmap_http_log $proxy_option --append-output"
    echo $nmap_command
    eval $nmap_command
}

nmap_udp() {
    echo "Running UDP nmap scan..."
    target_ip=$1
    if [[ -z "$target_ip" ]]; then
        target_ip=$ip
    fi
    if [[ -z "$target_ip" ]]; then
        echo "IP address must be set before running nmap."
        return 1
    fi
    local nmap_udp_log="nmap_udp_$ip.log"    
    if [[ -d "$log_dir" ]]; then
        nmap_udp_log="$log_dir/$nmap_udp_log"
    fi

    if [[ -f "$nmap_udp_log" ]]; then
        echo "$nmap_udp_log already exists, skipping nmap scan."
        return
    fi
    local nmap_command="sudo nmap -sU -sV -vv -oN $nmap_udp_log $target_ip"
    echo $nmap_command
    eval $nmap_command
    nmap_command="sudo nmap -sU -p 1-1024 -v $target_ip -oN $nmap_udp_log --append-output"
    echo $nmap_command
    eval $nmap_command
}

map_all() {
    nmap_tcp "$1" "$2"
    nmap_udp "$1" "$2"
}

autorecon_tcp() {
    echo "Running AutoRecon TCP scan..."
    if [[ -z "$ip" ]]; then
        echo "IP address and name must be set before running AutoRecon."
        return 1
    fi
    local autorecon_output=$project_name'_autorecon_tcp'
    if [[ -d "$autorecon_output" ]]; then
        echo "$autorecon_output already exists, skipping AutoRecon TCP scan."
        return
    fi
    autorecon -p T:1-65535 -o "$autorecon_output" $ip
}

autorecon_udp() {
    echo "Running AutoRecon UDP scan..."
    if [[ -z "$ip" ]]; then
        echo "IP address and name must be set before running AutoRecon."
        return 1
    fi
    local autorecon_output=$project_name"_autorecon_udp"
    if [[ -d "$autorecon_output" ]]; then
        echo "$autorecon_output already exists, skipping AutoRecon UDP scan."
        return
    fi
    autorecon -p U:1-1024 -o "$autorecon_output" $ip
}