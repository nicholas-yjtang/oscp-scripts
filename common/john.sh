#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

john_generic() {
    if [[ -z "$hash_file" ]]; then
        echo "Hash file must be set before running John the Ripper."
        return 1
    fi
    if [[ ! -f "$hash_file" ]]; then
        echo "$hash_file not found, cannot run John the Ripper."
        return 1
    fi
    if [[ -z "$john_wordlist" ]]; then
        john_wordlist="/usr/share/wordlists/rockyou.txt"
    fi
    local john_rule_option=""
    if [[ ! -z "$john_rule" ]]; then
      if [[ ! -f "$john_rule" ]]; then
            echo "John rule file not found, using default rules."
            john_rule="/usr/share/john/rules/best64.rule"
        fi
        echo "[List.Rules:generalRules]" > "john-local.conf"
        cat "$john_rule" >> "john-local.conf"
        john_rule_option="--rules=generalRules"
    fi
    john_cmd="john --wordlist=\"$john_wordlist\" $john_rule_option \"$hash_file\""
    if [[ ! -f john.done ]]; then
        echo "$john_cmd"
        eval "$john_cmd"
        echo "$john_cmd" > john.done
    else
        echo "John the Ripper has already been run. Skipping."
    fi

}

john_ssh_password() {
     if [[ -z "$identity" ]]; then
        echo "Identity file must be set before running hashcat for SSH password."
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.$identity"
    else
        echo "Using provided hash file: $hash_file"
    fi
    if [[ ! -f "$hash_file" ]]; then
        echo "Running ssh2john to generate hash file."
        ssh2john "$identity" > "$hash_file"
    else
        echo "$hash_file already exists, skipping ssh2john."
    fi
    john_generic
}

john_zip_password() {
    if [[ -z "$target_zip" ]]; then
        echo "Target zip file must be set before running john for zip password."
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.$target_zip"
    else
        echo "Using provided hash file: $hash_file"
    fi
    if [[ ! -f "$hash_file" ]]; then
        echo "Running zip2john to generate hash file."
        zip2john "$target_zip" > "$hash_file"
    else
        echo "$hash_file already exists, skipping zip2john."
    fi
    john_generic    
}

john_show() {
    if [[ -z "$hash_file" ]]; then
        echo "Hash file must be set before running John the Ripper --show."
        return 1
    fi
    john --show "$hash_file"
}

john_ansible_vault() {
    if [[ ! -z $1 ]]; then
        ansible_vaultfile="$1"
    fi
    if [[ -z "$ansible_vaultfile" ]]; then
        echo "Ansible vault file must be specified."
        return 1
    fi
    if [[ ! -f "$ansible_vaultfile" ]]; then
        echo "Ansible vault file does not exist."
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.$ansible_vaultfile"
    fi
    echo "Using ansible vault file: $ansible_vaultfile"
    python3 /usr/share/john/ansible2john.py "$ansible_vaultfile" | awk -F ':' '{print $2}' > "$hash_file"    
}

get_ansible_pass() {
    local target_file=$1
    if [[ -z "$target_file" ]]; then
        echo "Target file is not specified"
        return 1
    fi
    if [[ ! -f "$target_file" ]]; then
        echo "Target file does not exist"
        return 1
    fi
    if [[ -z "$ansible_vaultfile" ]]; then
        ansible_vaultfile="extracted.$target_file"
    fi
    if [[ -z "$vault_key" ]]; then
        vault_key="ansible_become_pass"
    fi
    echo "Extracting ansible vault key: $vault_key"
    awk '
        /'"$vault_key"':/ {
            found=1
            next
        }
        /:/ {
            found=0
            next
        }
        found {
            print        
        }    
    ' "$target_file" | tr -d ' ' > "$ansible_vaultfile"
}