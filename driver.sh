
PROJECT_NAME="TODO"

help() {
    cat <<EOF
${PROJECT_NAME} - TODO: short desc

SYNOPSIS
    
    ${PROJECT_NAME} [-h] SUBCOMMAND [SUBCOMMAND-OPTIONS...]

SUBCOMANDS

EOF
    for subcommand in ${SUPPORTED_SUBCOMMANDS[@]}; do
        ${subcommand}_short_help
    done
}

parse_args() {
    
    # give nothing do nothing
    [[ $# -eq 0 ]] && exit 0

    case "$1" in
        -h|--help|help)
            help
            exit 0
            ;;
        *)
            if grep -w -q "$1" <<< "${SUPPORTED_SUBCOMMANDS[@]}"; then
                CURRENT_SUBCOMMAND="$1"
                shift # past subcommand
                do_${CURRENT_SUBCOMMAND} $@
                exit $?
            fi

            error "unrecognized argument \`$1\`"
            ;;
    esac
}

main() {
    parse_args $@
}

main $@
