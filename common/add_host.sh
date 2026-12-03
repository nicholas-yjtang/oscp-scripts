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
    
    # Escape dots for regex
    local test_host=$(echo "$host" | sed 's/\./\\\./g')
    
    # Find existing entries with this hostname or IP
    local line_with_host=$(grep -n -E " $test_host( |$)" "$host_file" 2>/dev/null)
    local line_with_ip=$(grep -n -E "^$ip " "$host_file" 2>/dev/null | head -1)
    
    echo "line_with_host: $line_with_host"
    echo "line_with_ip: $line_with_ip"
    # Case 1: Neither hostname nor IP exists - add new line
    if [[ -z "$line_with_host" ]] && [[ -z "$line_with_ip" ]]; then
        echo "Adding $host with IP address $ip to $host_file."
        echo "$ip $host" | tee -a "$host_file"
        return 0
    fi
    
    # Case 2: IP exists with different hostname - add or reorder
    if [[ -z "$line_with_host" ]] && [[ ! -z "$line_with_ip" ]]; then
        echo "IP address $ip already exists, adding $host to that entry."
        
        # Consolidate all entries with this IP
        local all_hosts_for_ip=$(grep -E "^$ip " "$host_file" | sed 's/^[^ ]* //' | tr ' ' '\n' | grep -v "^$" | sort -u)
        
        # Build new line with target host first
        local new_line="$ip $host"
        while IFS= read -r other_host; do
            if [[ "$other_host" != "$host" ]]; then
                new_line="$new_line $other_host"
            fi
        done <<< "$all_hosts_for_ip"
        
        # Remove all duplicate lines with this IP
        sudo sed -i "/^$ip /d" "$host_file"
        
        # Add consolidated line
        echo "$new_line" >> "$host_file"
        echo "$host with IP address $ip successfully added/updated in $host_file."
        return 0
    fi
    
    # Case 3: Hostname exists - check if IP matches
    if [[ ! -z "$line_with_host" ]]; then
        echo "Hostname $host exists in $host_file."
        local line_num=$(echo "$line_with_host" | tail -n 1 | cut -d: -f1)
        echo "line_num: $line_num"
        local line_content=$(sed -n "${line_num}p" "$host_file")
        echo "line_content: $line_content"
        local current_ip=$(echo "$line_content" | awk '{print $1}')
        echo "current_ip: $current_ip"

        if [[ "$current_ip" == "$ip" ]]; then
            # Already correctly configured, just ensure hostname is first
            local other_hosts=$(echo "$line_content" | sed 's/^[^ ]* //' | tr ' ' '\n' | grep -v "^$")
            local new_line="$ip $host"
            while IFS= read -r other_host; do
                if [[ "$other_host" != "$host" ]]; then
                    new_line="$new_line $other_host"
                fi
            done <<< "$other_hosts"
            
            sudo sed -i "${line_num}s/.*/$new_line/" "$host_file"
            echo "$host with IP address $ip successfully added/updated in $host_file."
            for other_line in $(echo $line_with_host | cut -d: -f1); do
                if [[ "$other_line" != "$line_num" ]]; then
                    #remove the line with the old IP
                    sudo sed -i "${other_line}d" "$host_file"
                fi
            done

        else
            # IP mismatch - update IP and move hostname to front
            echo "Host $host already exists with different IP. Updating to $ip."
            
            # Remove hostname from any line with wrong IP
            sudo sed -i "s/^\([0-9.]*\) \(.*\) $host\( \|$\)/\1 \2\3/" "$host_file"
            sudo sed -i "s/^\([0-9.]*\) $host \(.*\)$/\1 \2/" "$host_file"
            
            # Clean up any malformed entries (double spaces, trailing spaces)
            sudo sed -i 's/  */ /g; s/ $//' "$host_file"
            
            # Remove empty lines
            sudo sed -i '/^$/d' "$host_file"
            
            # Check if new IP exists elsewhere
            if grep -q "^$ip " "$host_file"; then
                # Add to existing IP line, move hostname to front
                sudo sed -i "/^$ip /s/\(^$ip \)\(.*\)$/\1$host \2/" "$host_file"
                sudo sed -i "s/  */ /g; s/ $//" "$host_file"
            else
                # Add new entry with this IP and hostname
                echo "$ip $host" >> "$host_file"
            fi
            
            echo "$host with IP address $ip successfully added/updated in $host_file."
        fi
        return 0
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

