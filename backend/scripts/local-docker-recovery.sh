#!/bin/bash
set -euo pipefail

readonly label=com.talent-recommendation.local-docker-recovery
readonly docker_app=/Applications/Docker.app
readonly docker_socket="$HOME/.docker/run/docker.sock"
readonly agent_dir="$HOME/Library/LaunchAgents"
readonly agent_plist="$agent_dir/$label.plist"
readonly install_dir="$HOME/Library/Application Support/talent-recommendation"
readonly installed_script="$install_dir/local-docker-recovery.sh"
readonly gui_domain="gui/$UID"

is_console_user() {
    [[ "$UID" != 0 && "$(/usr/bin/stat -f %u /dev/console)" == "$UID" ]]
}

desktop_state() {
    LC_ALL=C /bin/ps -axww -o pid=,ppid=,uid=,lstart=,command= | classify_desktop_processes
}

classify_desktop_processes() {
    LC_ALL=C /usr/bin/awk -v uid="$UID" -v base="$docker_app/Contents/MacOS/" '
        function is_process(command, path) {
            return command == path || index(command, path " ") == 1
        }
        {
            command = $0
            for (i = 0; i < 8; i++) sub(/^[[:space:]]*[^[:space:]]+/, "", command)
            sub(/^[[:space:]]+/, "", command)
            if (is_process(command, base "com.docker.backend") ||
                is_process(command, base "com.docker.virtualization")) engine = 1
            if (is_process(command, base "Docker Desktop.app/Contents/MacOS/Docker Desktop")) {
                trays++
                if ($2 == 1 && $3 == uid && command ~ /[[:space:]]--name=tray([[:space:]]|$)/) {
                    orphan = $1 " " $4 " " $5 " " $6 " " $7 " " $8
                }
            }
        }
        END {
            if (engine || trays > 1 || (trays == 1 && !orphan)) print "busy"
            else if (trays == 1) print orphan
            else print "absent"
        }
    '
}

http_status() {
    /usr/bin/curl --disable --silent --noproxy '*' --max-time 3 --output /dev/null \
        --write-out '%{http_code}' "$@"
}

docker_responds() {
    local ping
    ping="$(http_status --unix-socket "$docker_socket" http://localhost/_ping)" && [[ "$ping" == 200 ]]
}

project_outage() {
    local url="http://127.0.0.1:$1/v1" health ready
    is_console_user && ! docker_responds &&
        health="$(http_status "$url/health")" && [[ "$health" == 200 ]] &&
        ready="$(http_status "$url/ready")" && [[ "$ready" == 503 ]]
}

recovery_log() {
    /usr/bin/logger -t "$label" "$1" || true
}

recover_desktop() {
    local port="$1" tray pid i attempt
    [[ -d "$docker_app" ]] && is_console_user || return 0
    tray="$(desktop_state)" || return 0
    [[ "$tray" == [0-9]* ]] && project_outage "$port" || return 0

    # Recheck the same PID and start time after a transition has had time to settle.
    /bin/sleep 10
    project_outage "$port" && [[ "$(desktop_state)" == "$tray" ]] || return 0
    pid="${tray%% *}"
    /bin/kill -TERM "$pid" || return 0
    recovery_log "Docker engine absent with project Web unready; sent TERM to orphan tray PID $pid."

    for ((i = 0; i < 20; i++)); do
        /bin/kill -0 "$pid" 2>/dev/null || break
        /bin/sleep 1
    done
    if /bin/kill -0 "$pid" 2>/dev/null; then
        recovery_log "Orphan Docker tray PID $pid did not exit after TERM."
        return 0
    fi

    for attempt in 1 2; do
        is_console_user && ! docker_responds && [[ "$(desktop_state)" == absent ]] || return 0
        if /usr/bin/open -g -a "$docker_app"; then
            recovery_log 'Requested Docker Desktop startup after orphan tray exited.'
            return 0
        fi
        recovery_log "Could not open Docker Desktop after orphan tray exited (attempt $attempt)."
        if [[ "$attempt" == 1 ]]; then /bin/sleep 2; fi
    done
    return 1
}

write_agent_plist() {
    local file="$1" port="$2"
    /usr/bin/plutil -create xml1 "$file"
    /usr/bin/plutil -insert Label -string "$label" "$file"
    /usr/bin/plutil -insert ProgramArguments -array "$file"
    /usr/bin/plutil -insert ProgramArguments.0 -string /bin/bash "$file"
    /usr/bin/plutil -insert ProgramArguments.1 -string "$installed_script" "$file"
    /usr/bin/plutil -insert ProgramArguments.2 -string run "$file"
    /usr/bin/plutil -insert ProgramArguments.3 -string "$port" "$file"
    /usr/bin/plutil -insert StartInterval -integer 60 "$file"
    /usr/bin/plutil -insert RunAtLoad -bool YES "$file"
    /usr/bin/plutil -lint -s "$file"
}

stop_agent() {
    if /bin/launchctl print "$gui_domain/$label" >/dev/null 2>&1; then
        /bin/launchctl bootout "$gui_domain/$label"
    fi
}

install_agent() (
    umask 077
    /bin/mkdir -p "$agent_dir" "$install_dir"
    temp_plist="$(/usr/bin/mktemp "$agent_dir/$label.XXXXXX")"
    trap '/bin/rm -f -- "$temp_plist"' EXIT
    write_agent_plist "$temp_plist" "$1"
    stop_agent
    /usr/bin/install -m 700 "${BASH_SOURCE[0]}" "$installed_script"
    /bin/mv -f -- "$temp_plist" "$agent_plist"
    /bin/launchctl bootstrap "$gui_domain" "$agent_plist"
    printf '已安装 Docker Desktop 故障恢复。Web 端口为 %s。\n' "$1"
)

usage() {
    printf '%s\n' '用法：./backend/scripts/local-docker-recovery.sh install [Web 端口]' \
        '      ./backend/scripts/local-docker-recovery.sh uninstall'
}

main() {
    local action="${1:-}" port="${2:-8000}"
    case "$action" in
        -h|--help) usage; return 0 ;;
        install|run)
            if [[ "$#" -gt 2 || ! "$port" =~ ^[1-9][0-9]{0,4}$ ]] || ((port > 65535)); then
                usage >&2
                return 2
            fi
            ;;
        uninstall) [[ "$#" == 1 ]] || { usage >&2; return 2; } ;;
        *) usage >&2; return 2 ;;
    esac

    if [[ "$OSTYPE" != darwin* ]] || ! is_console_user; then
        [[ "$action" == run ]] && return 0
        printf '%s\n' '请以当前登录 macOS 图形桌面的用户运行。' >&2
        return 1
    fi

    case "$action" in
        install) install_agent "$port" ;;
        uninstall)
            stop_agent
            /bin/rm -f -- "$agent_plist" "$installed_script"
            printf '%s\n' '已卸载 Docker Desktop 故障恢复。'
            ;;
        run) recover_desktop "$port" ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
