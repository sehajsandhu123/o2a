#!/bin/bash

CYAN=$'\e[0;36m'
YELLOW=$'\e[0;33m'
NC='\033[0m' # No Color

# Check for missing spaces between Jinja/variable braces
check_jinja_spacing() {
    local file="$1"
    grep -n '}}{{' "$file" | while read -r line; do
        echo -e "${CYAN}WARNING: Possible missing space between Jinja/variable braces - $file:$line${NC}"
        echo -e "${CYAN}         Consider changing '}}{{' to '}} {{'${NC}"
    done
}

# Check for wf functions being used
check_wf_functions() {
    local file="$1"
    grep -PHn --color '(\bwf\.|\${wf:|{{ *wf\.)' "$file" | while read -r line; do
        echo -e "${YELLOW}ALERT: Oozie workflow function detected - $line${NC}"
        echo -e "${YELLOW}       Convert to Airflow XComs using {{ ti.xcom_pull(...) }}${NC}"
    done
}

process_files() {
    local dir="${1:-.}"

    find "$dir" -type f \( -name "*.py" \) | while read -r file; do
        check_jinja_spacing "$file"
    done
    
    find "$dir" -type f \( -name "*.py" \) | while read -r file; do
        check_wf_functions "$file"
    done
}

# Usage: ./check_convert.sh [directory]
process_files "${1:-$PWD}"
