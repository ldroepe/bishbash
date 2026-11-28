
ME=${0##*/} # strip paths
ME=${ME%.*} # strip file extension

error() {
    local header="error: ${ME}:"
    [[ $# -gt 1 ]] && { header="${header} ${1}:"; shift; }
    echo "${header} $1" >&2
    exit 1
}

warning() {
    local header="warning: ${ME}:"
    [[ $# -gt 1 ]] && { header="${header} ${1}:"; shift; }
    echo "${header} $1" >&2
}

assert_root() {
    [[ $UID -eq 0 ]] || error "must be root!"
}
