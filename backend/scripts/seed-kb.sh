#!/usr/bin/env bash
set -euo pipefail
database="${1:-talent_recommendation}"
container="${2:-talent-recommendation-mysql-1}"
[[ "$database" =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]] || { printf 'Invalid database name\n' >&2; exit 2; }
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

COPYFILE_DISABLE=1 tar --no-xattrs -cf - -C "$root/docs/种子数据" . |
  docker exec -i "$container" sh -ec '
    target="$1"
    scratch="$(mktemp -d /tmp/resume-kb.XXXXXX)"
    trap "rm -rf \"$scratch\"" EXIT
    tar -xf - -C "$scratch"
    cd "$scratch"
    export MYSQL_PWD="$MYSQL_PASSWORD"
    mysql_seed() {
      mysql --default-character-set=utf8mb4 --max-allowed-packet=64M -u "$MYSQL_USER" "$target" "$@"
    }
    for prefix in 02 03 05 04 06 07 08 09 10 11; do
      set -- "$prefix"-*.sql
      if [ ! -s "$1" ]; then
        printf "空种子 %s\n" "$prefix"
        continue
      fi
      case "$prefix" in
        02) table=kb_skill;;
        03) table=kb_language;;
        04) table=kb_position;;
        05) table=kb_industry;;
        06) table=kb_function;;
        07) table=kb_company;;
        08) table=kb_school;;
        09) table=kb_major;;
        10) table=kb_certificate;;
        11) table=kb_region;;
      esac
      count="$(mysql_seed -N -e "SELECT COUNT(*) FROM $table")"
      if [ "$count" -ne 0 ]; then
        printf "保留现有数据 %s (%s)\n" "$table" "$count"
        continue
      fi
      sed -E "/^[[:space:]]*[Uu][Ss][Ee][[:space:]]+/d" "$1" > source.sql
      mysql_seed -e "source $scratch/source.sql"
      printf "已导入 %s %s\n" "$table" "$(mysql_seed -N -e "SELECT COUNT(*) FROM $table")"
    done
    mysql_seed < "14-院校985工程属性.sql"
    mysql_seed < "15-院校211工程属性.sql"
    mysql_seed < "16-有来源的院校企业榜单.sql"
    printf "已核对 985、211 工程院校属性和具名榜单\n"
  ' seed-kb "$database"
