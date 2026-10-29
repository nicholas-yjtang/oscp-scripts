#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

compile_cpp() {
    if [[ -z "$target_os" ]]; then
        target_os="ubuntu:20.04"
        echo "target_os is not set, going to use the default $target_os"
    fi
    if [[ $target_os == "debian:9.0" ]]; then
        echo "# Main repositories
deb [trusted=yes] http://archive.debian.org/debian/ stretch main contrib non-free
# Security updates
deb [trusted=yes] http://archive.debian.org/debian-security/ stretch/updates main contrib non-free" > updates_sources.list
        preupdate_action="echo \"$(cat updates_sources.list)\" > /etc/apt/sources.list &&"
    fi
    if [[ $target_os == "debian:10.0" ]]; then
        echo "# Main repositories
deb [trusted=yes] http://archive.debian.org/debian/ buster main contrib non-free
# Security updates
deb [trusted=yes] http://archive.debian.org/debian-security/ buster/updates main contrib non-free" > updates_sources.list
        preupdate_action="echo \"$(cat updates_sources.list)\" > /etc/apt/sources.list &&"
    fi
    if [[ $target_os == "centos:7" ]] || [[ $target_os == "centos:8" ]]; then
        preupdate_action="sed -i 's/mirror\.centos\.org/vault.centos.org/g' /etc/yum.repos.d/CentOS-*.repo &&"
        preupdate_action+="sed -i 's/^#.*baseurl=http/baseurl=http/g' /etc/yum.repos.d/CentOS-*.repo &&"
        preupdate_action+="sed -i 's/^mirrorlist=http/#mirrorlist=http/g' /etc/yum.repos.d/CentOS-*.repo &&"
    fi
    if [[ $target_os == "centos:8" ]] || [[ $target_os == "centos:8" ]]; then
        preupdate_action="sed -i 's/mirror\.centos\.org/vault.centos.org/g' /etc/yum.repos.d/CentOS-*.repo &&"
        preupdate_action+="sed -i 's/^#.*baseurl=http/baseurl=http/g' /etc/yum.repos.d/CentOS-*.repo &&"
        preupdate_action+="sed -i 's/^mirrorlist=http/#mirrorlist=http/g' /etc/yum.repos.d/CentOS-*.repo &&"
        package_manager="yum"
    fi    
    if [[ $target_os == "ubuntu:12.04" ]]; then
        preupdate_action="sed -i 's/archive.ubuntu.com/old-releases.ubuntu.com/g' /etc/apt/sources.list &&"
        preupdate_action+="sed -i 's/security.ubuntu.com/old-releases.ubuntu.com/g' /etc/apt/sources.list &&"
        package_manager="apt-get"
    fi
    if [[ -z "$make_command" ]]; then
        make_command="make"
    fi
    if [[ ! -z "$extra_packages" ]]; then
        echo "Adding extra packages to the apt installation, $extra_packages"
    fi
    if [[ ! -z "$preupdate_action" ]]; then
        echo "Running preupdate_action: $preupdate_action"
    fi
    local install_command=""
    local update_command=""
    if [[ -z $package_manager ]]; then
        package_manager="apt"
        install_command="DEBIAN_FRONTEND=noninteractive $package_manager install -y"
        update_command="$package_manager update"
    elif [[ $package_manager == "apt-get" ]]; then
        install_command="DEBIAN_FRONTEND=noninteractive $package_manager install -y"
        update_command="$package_manager update"
    elif [[ $package_manager == "yum" ]]; then
        install_command="$package_manager -y install"
        update_command="echo not updating" #"$package_manager -y update"
    else
        echo "Unknown package manager: $package_manager"
        return 1
    fi
    local exploit_dir="/opt/exploit"
    local setpriv="setpriv --reuid=$(id -u) --regid=$(id -g) --clear-groups "
    docker run -v "$(pwd):$exploit_dir" -w "$exploit_dir" --rm "$target_os" /bin/bash -c "$preupdate_action $update_command && $install_command gcc binutils make $extra_packages && $setpriv $make_command"

}