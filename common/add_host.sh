#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")
add_host() {
    local host=$1
    local ip=$2
    if [[ -z $host ]]; then
        echo "Host name is required."
        exit 1
    fi
    if [[ -z $ip ]]; then
        echo "IP address is required."
        exit 1
    fi
    if [[ -z $host_file ]]; then
        host_file="/etc/hosts"
    fi
    host=${host,,} # Convert to lowercase
    local test_host=$(echo "$host" | sed 's/\./\\\./g') # Escape dots
    local hostname_found=$(cat "$host_file" |  grep -E " $test_host( |$)" | awk '{print $1}')
    local ip_found=$(cat "$host_file" | grep -E "$ip " | awk '{print $1}')
    if [[ -z "$hostname_found" ]] && [[ -z "$ip_found" ]]; then
        echo "Adding $host with IP address $ip to $host_file."
        echo "$ip $host" | tee -a "$host_file"
    fi
    if [[ -z "$hostname_found" ]] && [[ ! -z "$ip_found" ]]; then
        echo "IP address $ip already exists in $host_file, updating $host."
        sed -E 's/'$ip'(.*)/'$ip'\1 '$host'/' "$host_file" > /tmp/hosts.tmp && cat /tmp/hosts.tmp > "$host_file"
    fi
    if [[ ! -z "$hostname_found" ]] && [[ -z "$ip_found" ]]; then
        echo "Host $host already exists in $host_file, updating IP address to $ip."
        sed -E 's/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(.*) '$host'/'$ip'\1 '$host'/' "$host_file" > /tmp/hosts.tmp && cat /tmp/hosts.tmp > "$host_file"
    fi
    local final_check=$(cat "$host_file" | grep -E " $test_host( |$)" | grep $ip)
    if [[ -z "$final_check" ]]; then
        echo "Host $host already exists in $host_file, updating IP address to $ip."
        sed -E 's/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(.*) '$host'/'$ip'\1 '$host'/' "$host_file" > /tmp/hosts.tmp && cat /tmp/hosts.tmp > "$host_file"
    else
        echo "$host with IP address $ip successfully added/updated in $host_file."
    fi
}

# check if script was sourced
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    host=$1
    ip=$2
    if [[ -z "$host" ]] || [[ -z "$ip" ]]; then
        echo "Usage: $0 <HOST> <IP_ADDRESS>" 
        exit 1               
    else
        add_host "$host" "$ip"        
    fi     
fi

