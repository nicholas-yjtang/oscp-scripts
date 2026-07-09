#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

rpc_enumerate() {
    local log_file=""
    if [[ -z $log_file ]]; then
        log_file="$log_dir/rpc_$target_ip.log"
    fi
    if [[ -f "$log_file" ]]; then
        echo "$log_file already exists, skipping RPC enumeration."
        return
    fi
    rpcinfo $ip | tee -a $log_file
    nmap -sSUC -p111 $ip | tee -a $log_file
}

run_showmount() {
    local log_file=""
    if [[ -z $log_file ]]; then
        log_file="$log_dir/showmount_$target_ip.log"
    fi
    if [[ -f "$log_file" ]]; then
        echo "$log_file already exists, skipping showmount."
        return
    fi
    showmount -e $ip | tee -a $log_file
}

mount_nfs() {
    if [[ -z $target_path ]]; then
        echo "Target path not provided, cannot mount NFS share."
        return 1
    fi
    if [[ -d "mnt" ]]; then
        echo "Directory mnt already exists, skipping creation."
    else
        mkdir mnt
    fi
    if findmnt | grep -q "mnt"; then
        echo "NFS share already mounted, skipping mount."
        return 0
    fi
    sudo mount -t nfs $ip:$target_path mnt -o nolock

}

umount_nfs() {
    if findmnt | grep -q "mnt"; then
        sudo umount mnt
    else
        echo "NFS share not mounted, skipping unmount."
    fi
}