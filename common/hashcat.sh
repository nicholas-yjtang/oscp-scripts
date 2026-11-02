#!/bin/bash

convert_zip_to_hashcat() {
    if [[ -z $target_zip ]]; then
        echo "Please set a target_zip file"
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        echo "Please set a hash_file"
        return 1
    fi

    local url="https://github.com/hashstation/zip2hashcat/archive/refs/heads/main.zip"    
    if [[ ! -d zip2hashcat-main ]]; then
        echo "Directory zip2hashcat-main does not exist."
        wget "$url" -O zip2hashcat.zip
        unzip zip2hashcat.zip
    fi
    if [[ ! -f zip2hashcat ]]; then
        pushd zip2hashcat-main || return 1 
        make
        cp zip2hashcat ../
        popd || exit 1
    fi
    ./zip2hashcat $target_zip > $hash_file
}

convert_pdf_to_hashcat() {
    if [[ -z $target_pdf ]]; then
        echo "Please set a target_pdf file"
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        echo "Please set a hash_file"
        return 1
    fi

    local url="https://github.com/sighook/pdf2hashcat/archive/refs/heads/master.zip"
    if [[ ! -d pdf2hashcat ]]; then
        echo "Directory pdf2hashcat-master does not exist."
        wget "$url" -O pdf2hashcat.zip
        unzip pdf2hashcat.zip
        mv pdf2hashcat-master pdf2hashcat
    fi
    cp pdf2hashcat/pdf2hashcat.py .
    python3 pdf2hashcat.py "$target_pdf" > "$hash_file"
}
    
hashcat_generic_kdf() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.kdf"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=10900  # PBKDF2-HMAC-SHA256 hash mode
    hashcat_generic
}

hashcat_double_md5() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.doublemd5"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=2600  # Double MD5 hash mode
    hashcat_generic
}

hashcat_apache_md5() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.apachemd5"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=1600  # Apache MD5 hash mode
    hashcat_generic
}

hashcat_pdf_14_16() {

    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.pdf"
        echo "Setting default hash_file to $hash_file"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=10500
    hashcat_generic

}
hashcat_pkzip() {

    if [[ -z "$hash_file" ]]; then
        hash_file=hashes.pkzip
        echo "Setting default hash_file to $hash_file"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=17200
    hashcat_generic
}

hashcat_zip() {

    if [[ -z "$hash_file" ]]; then
        hash_file=hashes.zip
        echo "Setting default hash_file to $hash_file"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=13600
    hashcat_generic

}

# linux shadow file contents
hashcat_sha512() {

    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.sha512"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=1800  # SHA-512 hash mode
    if [[ -z "$hashcat_rule" ]]; then
        enable_hashcat_rules="false"
    fi  
    hashcat_generic
}

hashcat_kerberoast() {    
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.kerberoast"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=13100  # Kerberoast hash mode
    hashcat_generic 
}

hashcat_sha1() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.sha1"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=100  # SHA-1 hash mode
    hashcat_generic
}

hashcat_sha256crypt() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.sha256crypt"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=7400  # SHA-256 crypt unix
    hashcat_generic
}

hashcat_sha256() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.sha256"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=1400  # SHA-256 hash mode
    hashcat_generic
}

hashcat_sha512crypt() {
    if [[ -z $hash_file ]]; then
        hash_file="hashes.sha512crypt"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=1800  # SHA-512 crypt unix
    hashcat_generic
}

hashcat_md5crypt() {
    if [[ -z $hash_file ]]; then
        hash_file="hashes.md5crypt"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=500  # MD5 crypt unix
    hashcat_generic
}

hashcat_asrep_kerberoast() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.asreproast"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=18200  # AS-REP Kerberos hash mode
    hashcat_generic
}

hashcat_show() {    
    if [[ -z "$hash_file" ]]; then
        echo "Hash file must be set before running hashcat --show."
        return 1
    fi
    local hash_mode_option=""
    if [[ ! -z "$hash_mode" ]]; then
        hash_mode_option="-m $hash_mode"
    fi
    local cmd="hashcat --show $hash_mode_option $hash_file $hashcat_addition_options"
    #show both, since its unclear if the host has the same version of hashcat as the local machine, so show both
    echo "$cmd"
    if ssh "$host_username@$host_computername" "$cmd"; then
        echo "Hashcat --show completed successfully on remote host."
    fi
    eval "$cmd"
         
}

hashcat_kdbx() {
    if [[ ! -z "$1" ]]; then
        kdbx_file="$1"
    fi    
    if [[ -z "$kdbx_file" ]]; then
        echo "KDBX file must be set before running hashcat for KDBX."
        return 1
    fi
    if [[ ! -f "$kdbx_file" ]]; then
        echo "KDBX file $kdbx_file not found, cannot run hashcat for KDBX."
        return 1
    fi
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.keepass"
    else
        echo "Using provided hash file: $hash_file"
    fi
    if [[ ! -f "$hash_file" ]] || [[ ! -s "$hash_file" ]]; then
        echo "Running keepass2john to generate hash file."
        keepass2john "$kdbx_file" > "$hash_file"
        local filename=""
        filename=$(basename "$kdbx_file")
        filename="${filename%.*}"
        echo "filename=$filename"
        sed -i 's/^'"$filename"'://g' "$hash_file"
    else
        echo "$hash_file already exists, skipping keepass2john."
    fi
    hashcat_keepass

}
hashcat_keepass() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.keepass"
    else
        echo "Using provided hash file: $hash_file" 
    fi
    hash_mode=13400  # KeePass hash mode
    hashcat_generic
}

hashcat_ntlm() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.ntlm"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=1000
    hashcat_generic
}

hashcat_md5() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.md5"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=0  # MD5 hash mode
    hashcat_generic

}
hashcat_lm() {

    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.lm"
    else
        echo "Using provided hash file: $hash_file"
    fi
    hash_mode=3000  # LM hash mode
    hashcat_generic
}

hashcat_net_ntlm() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.netntlm"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=5600  # NetNTLMv2 hash mode
    hashcat_generic
}

hashcat_drupal7() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.drupal7"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=7900  # Drupal7 hash mode
    hashcat_generic
}

hashcat_phpass() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.phpass"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=400  # phpass hash mode
    if [[ -z "$hashcat_rule" ]]; then
        enable_hashcat_rules="false"
    fi  
    hashcat_generic
}

hashcat_php_bcrypt() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.phpbcrypt"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=3200  # bcrypt hash mode
    hashcat_addition_options="-D 1,2"
    #bcrypt is hard, so no point with rules
    if [[ -z "$hashcat_rule" ]]; then
        enable_hashcat_rules="false"
    fi    
    hashcat_generic
}

hashcat_ssh_password() {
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
        ssh2john "$identity" > "$hash_file"
    else
        echo "$hash_file already exists, skipping ssh2john."
    fi
    if [[ ! -f "$hash_file" ]] || [[ ! -s "$hash_file" ]]; then
        echo "Hash file $hash_file not found or empty, cannot run hashcat for SSH password."
        return 1
    fi
    echo "Check and ensure the you are using the correct hash mode"
    cat "$hash_file"
    hashcat -h | grep -i "ssh"
    if [[ -z "$hash_mode" ]]; then
        hash_mode=22921
    fi
    hashcat_generic
}

hashcat_mysql5() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.mysql5"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=300  # MySQL5 hash mode
    hashcat_generic
}

hashcat_dcc2() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.dcc2"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=2100  # DCC2 hash mode
    enable_hashcat_rules="false" 
    hashcat_generic
}

hashcat_descrypt() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.descrypt"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=1500  # DEScrypt hash mode
    hashcat_generic
}

hashcat_ansible_vault() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes.ansible.vault"
    else
        echo "Using provided hash file: $hash_file"
    fi    
    hash_mode=16900  # Ansible Vault hash mode
    hashcat_generic
}

#temporary stop gap because of mismatch version of hashcat on host and local, need to update hashcat on host and then can remove this function and just use hashcat_generic for all hashcat runs
update_hashcat_rule() {
    local hashcat_cmd=$1
    if [[ -z "$hashcat_cmd" ]]; then
        echo "Hashcat command must be provided to update_hashcat_rule."
        return 1
    fi
    if [[ "$hashcat_cmd" == *"best64.rule"* ]]; then
        hashcat_cmd="$(echo $hashcat_cmd | sed -E 's/best64\.rule/best66\.rule/g')"
    fi
    echo $hashcat_cmd
}


run_local_hashcat() {
    local hashcat_cmd=$1
    local hashcat_show_cmd=$2
    if [[ -z "$hashcat_cmd" ]]; then
        echo "Hashcat command must be provided to run_local_hashcat."
        return 1
    fi
    if [[ -z "$hashcat_show_cmd" ]]; then
        echo "Hashcat show command must be provided to run_local_hashcat."
        return 1
    fi
    hashcat_cmd=$(update_hashcat_rule "$hashcat_cmd")
    echo $hashcat_cmd
    eval "$hashcat_cmd"
    echo $hashcat_show_cmd
    eval "$hashcat_show_cmd"

}

hashcat_generic() {
    if [[ -z "$hash_file" ]]; then
        hash_file="hashes"
    fi
    if [[ ! -f "$hash_file" ]] || [[ ! -s "$hash_file" ]]; then
        echo "Hash file $hash_file not found or empty"
        return 1
    fi
    if [[ -f "$hash_file.done" ]]; then
        echo "Hash file $hash_file has already been cracked, skipping hashcat."
        return 0
    fi
    if [[ -z "$hashcat_addition_options" ]]; then
        echo "No additional hashcat options set."
    fi
    if [[ -z "$hashcat_rule" ]]; then
        hashcat_rule="/usr/share/hashcat/rules/best64.rule"
    elif [[ $hashcat_rule == "custom.rule" ]]; then
        echo "Copying custom hashcat rule to host for cracking"
        scp "$hashcat_rule" "$host_username@$host_computername:~/$hashcat_rule"
    fi
    if [[ -z "$hashcat_wordlist" ]]; then
        hashcat_wordlist="/usr/share/wordlists/rockyou.txt"
    elif [[ $hashcat_wordlist == "custom.txt" ]]; then
        echo "Copying custom hashcat wordlist to host for cracking"
        scp "$hashcat_wordlist" "$host_username@$host_computername:~/$hashcat_wordlist"
    fi
    if [[ -z "$hash_mode" ]]; then
        echo "Hash mode must be set before running hashcat."
        return 1
    fi
    if [[ ! -z $enable_hashcat_rules ]] && [[ $enable_hashcat_rules == "false" ]]; then
        hashcat_rule=""
    fi
    local hashcat_rule_option=""
    if [[ ! -z "$hashcat_rule" ]]; then
        hashcat_rule_option="-r $hashcat_rule"
    fi
    echo "$hash_file found, running hashcat for hash mode $hash_mode"
    dos2unix "$hash_file"
    local hashcat_cmd="hashcat -m $hash_mode $hash_file $hashcat_wordlist $hashcat_rule_option $hashcat_addition_options --force"
    local hashcat_show_cmd="hashcat --show -m $hash_mode $hash_file $hashcat_addition_options"
    echo "$hashcat_cmd"
    if use_host_for_cracking; then
        if scp "$hash_file" "$host_username@$host_computername:~/$hash_file"; then
            echo "scp completed successfully on remote host."
            if ssh "$host_username@$host_computername" "$hashcat_cmd"; then
                echo "Hashcat completed successfully on remote host."            
                ssh "$host_username@$host_computername" "$hashcat_show_cmd"
            else
                echo "Hashcat failed on remote host. Running hashcat locally as fallback."
                run_local_hashcat "$hashcat_cmd" "$hashcat_show_cmd"
            fi
        else
            echo "scp failed on remote host. Running hashcat locally as fallback"
            run_local_hashcat "$hashcat_cmd" "$hashcat_show_cmd"
        fi
    else
        run_local_hashcat "$hashcat_cmd" "$hashcat_show_cmd"
    fi
    touch "$hash_file.done"
}