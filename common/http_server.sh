#!/bin/bash
SCRIPTDIR=$(dirname "${BASH_SOURCE[0]}")
# shellcheck source=~/oscp/scripts/common/project.sh
source "$SCRIPTDIR/project.sh"
# shellcheck source=~/oscp/scripts/common/network.sh
source "$SCRIPTDIR/network.sh"

start_http_server() {
    if [ ! -z "$1" ]; then
        http_port=$1
    fi
    if [ -z "$http_port" ]; then
        http_port=80
        echo "Going to use default HTTP port $http_port"
    fi
    if [ -z "$http_ip" ]; then
        http_ip=$(get_host_ip)
    fi
    if pgrep -f "python3 -m http.server $http_port"; then
        echo "HTTP server is already running on port $http_port."
        return 1
    fi
    echo "Starting HTTP server on port $http_port"
    python3 -m http.server "$http_port" 2>&1 | tee -a "$log_dir/http.log" &
}

stop_http_server() {
    if [ ! -z "$1" ]; then
        http_port=$1
    fi
    if pgrep -f "python3 -m http.server $http_port"; then
        echo "Stopping HTTP server on port $http_port"
        pkill -f "python3 -m http.server $http_port"
    else
        echo "No HTTP server is running on port $http_port."
    fi
}

start_webdav_server() {
    if [ -z "$http_port" ]; then
        http_port=80
        echo "Going to use default HTTP port $http_port"
    fi
    if [ -z "$http_ip" ]; then
        http_ip=$(get_host_ip)
    fi   
    cat > config.yml << EOF
port: $http_port
directory: /data
permissions: RC
debug: true
EOF
    echo "Starting WebDAV server on port $http_port"
    docker run -d --user $(id -u):$(id -g) -p "$http_port":"$http_port" -v "$(pwd)/config.yml:/config.yml:ro" -v "$(pwd):/data" hacdias/webdav:latest -c /config.yml
    docker_id=$(docker ps | grep hacdias/webdav | awk '{print $1}')
    docker logs -f "$docker_id" 2>&1 | tee >(remove_color_to_log >> $log_dir/webdav.log) &

}

stop_webdav_server(){

    container_id=$(docker ps -f ancestor=hacdias/webdav --format "{{.ID}}" | head -n 1)
    if [ ! -z "$container_id" ]; then
        echo "Stopping WebDAV server with container ID: $container_id"  
        docker stop "$container_id"
    fi  
}

start_php_server() {
    if [ -z "$http_port" ]; then
        http_port=80
        echo "Going to use default HTTP port $http_port"
    fi
    if [ -z "$http_ip" ]; then
        http_ip=$(get_host_ip)
    fi      
    if [[ -z $target_var_www_html ]]; then
        target_var_www_html=$(pwd)
    fi
    local error_log_file="$(pwd)/error-logging.ini"
    if [[ ! -f $error_log_file ]]; then
cat << EOF > "$error_log_file"
log_errors = On
error_log = /dev/stderr
error_reporting = E_ALL
EOF
    fi
    if [[ ! -d php_tmp ]]; then
        mkdir php_tmp
        sudo chown -R www-data:www-data php_tmp
    fi
    docker run -d -p "$http_port":80 -v "$(pwd)/php_tmp:/opt/tmp" -v "$target_var_www_html:/var/www/html" -v "$error_log_file:/usr/local/etc/php/conf.d/error-logging.ini" php:8-apache
}

stop_php_server() {
    docker_id=$(docker ps -f ancestor=php:8-apache --format "{{.ID}}") 
    if [ ! -z "$docker_id" ]; then
        echo "Stopping PHP server with container ID: $docker_id"
        docker stop "$docker_id"
    fi    
}


prepare_http_server() {
    if [[ -z "$http_port" ]]; then
        echo "HTTP port is not set. Please set or start the http server"
        exit 1
    fi
    if [[ -z "$http_ip" ]]; then
        echo "HTTP IP is not set. Please set or start the http server"
        exit 1
    fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    if [[ -z "$1" ]]; then
        echo "Usage: $0 <start|stop|start-webdav|stop-webdav>"
        exit 1
    fi
    if [[ "$1" == "start" ]]; then
        start_http_server "$2"
    elif [[ "$1" == "stop" ]]; then
        stop_http_server "$2"
    elif [[ "$1" == "start-webdav" ]]; then
        start_webdav_server "$2"
    elif [[ "$1" == "stop-webdav" ]]; then
        stop_webdav_server "$2"
    else
        echo "Invalid option. Use 'start', 'stop', 'start-webdav' or 'stop-webdav'."
        exit 1
    fi
fi
