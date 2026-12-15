#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")

login_filebrowser() {
    if  [[ -z $1 ]]; then
        target_url="http://$ip:8080"
    fi
    if [[ -z $target_url ]]; then
        target_url="http://$ip:8080"
        echo "Target URL set to $target_url"
    fi
    echo "Logging in to Filebrowser at $target_url"
    if [[ -z $username ]]; then
        echo "Username is not set"
        return 1
    fi
    if [[ -z $password ]]; then
        echo "Password is not set"
        return 1
    fi
    if [[ -z $cookie_jar ]]; then
        cookie_jar="filebrowser_cookie.txt"
    fi
    response=$(curl -s "$target_url/api/login" $proxy_option \
        -d "{
            \"username\": \"$username\",
            \"password\": \"$password\",
            \"recaptcha\": \"\"
        }" )
    if [[ -z $response ]]; then
        echo "No response from server"
        return 1
    fi
    echo "Login response: $response"
    api_token=$(echo "$response")
    curl -s "$target_url/api/usage" $proxy_option \
        -b "auth=$api_token" -c $cookie_jar \
        -H "X-Auth: $api_token"
}

upload_filebrowser() {
    if [[ -z $target_url ]]; then
        echo "Target URL is not set"
        return 1
    fi
    if [[ -z $api_token ]]; then
        echo "API token is not set"
        return 1
    fi
    if [[ ! -z "$1" ]]; then
        target_file_path="$1"
        echo "Target file is set to $target_file_path"
    fi
    if [[ -z $target_file_path ]]; then
        echo "Target file is not set"
        return 1
    fi
    if [[ ! -z "$2" ]]; then
        target_upload_file="$2"
        echo "Target upload file is set to $target_upload_file"
    fi
    if [[ -z $target_upload_file ]]; then
        echo "Target upload file is not set"
        return 1
    fi
    curl -s "$target_url/api/resources/$target_file_path" $proxy_option \
        -b $cookie_jar  -c $cookie_jar \
        -H "X-Auth: $api_token" \
        --data-binary "@$target_upload_file"

}

get_content_filebrowser() {
    if [[ -z $target_url ]]; then
        echo "Target URL is not set"
        return 1
    fi
    if [[ -z $api_token ]]; then
        echo "API token is not set"
        return 1
    fi
    if [[ ! -z "$1" ]]; then
        target_file_path="$1"
        echo "Target file is set to $target_file_path"
    fi
    if [[ -z $target_file_path ]]; then
        echo "Target file is not set"
        return 1
    fi
    response=$(curl -s "$target_url/api/resources/$target_file_path" $proxy_option \
        -b $cookie_jar  -c $cookie_jar \
        -H "X-Auth: $api_token")
    if [[ -z $response ]]; then
        echo "No response from server"
        return 1
    fi
    echo "$response" | jq ".content"
}