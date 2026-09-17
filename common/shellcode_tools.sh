#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

convert_to_shellcode_srdi() {
    local url1="https://github.com/monoxgas/sRDI/raw/refs/heads/master/Python/ConvertToShellcode.py"
    local url2="https://github.com/monoxgas/sRDI/raw/refs/heads/master/Python/ShellcodeRDI.py"
    local input_file="$1"
    if [[ ! -f ConvertToShellcode.py ]]; then
        wget -O ConvertToShellcode.py "$url1"
    fi
    if [[ ! -f ShellcodeRDI.py ]]; then
        wget -O ShellcodeRDI.py "$url2"
    fi
    if [[ -z "$srdi_output_format" ]]; then
        srdi_output_format="raw"
    fi
    local srdi_output_format_command="-of $srdi_output_format"
    local command="python ConvertToShellcode.py $srdi_additional_options $srdi_output_format_command $input_file"
    echo "Executing command: $command"
    eval "$command"
    if [[ "$srdi_output_format" == "raw" ]]; then
        payload_output=${input_file%.*}.bin
    else
        payload_output=${input_file%.*}.txt
    fi

}

convert_to_shellcode_donut() {
    local url="https://github.com/TheWover/donut/releases/download/v1.1/donut_v1.1.tar.gz"
    local input_file="$1"
    if [[ ! -f donut_v1.1.tar.gz ]]; then
        wget -O donut_v1.1.tar.gz "$url"
        tar -xzf donut_v1.1.tar.gz
    fi    
    local command="./donut -a 2 -e 1 -o ${input_file%.*}.bin -i $input_file"
    echo "Executing command: $command"
    eval "$command"
    payload_output="${input_file%.*}.bin"

}