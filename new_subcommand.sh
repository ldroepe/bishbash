#!/usr/bin/env bash

ME=${0##*/} # strip paths
ME=${ME%.*} # strip file extension

source ./utils.sh

help() {
    cat <<EOF
${ME} - generate a new subcommand template

SYNOPSIS
    
    ${ME} subcommand [parent-subcommand...]

DESCRIPTION
    
    ${ME} generates a template for a new subcommand in the CLI that you're
    currently writing
EOF
}

parse_args() {

    [[ $# -lt 1 ]] && error "subcommand is required"

    case "$1" in
        -h|--help|help)
            help
            exit 0
            ;;
        *)
            SUBCOMMAND="$1"
            shift
            ;;
    esac

    PARENT_SUBCOMMANDS=($@)
}

subcommand_template_callback() {
    cat >$filename <<EOT
${fn_header}_short_help() {
    cat <<EOF
    ${subcommand}   TODO: short desc
EOF
}

${fn_header}_help() {
    cat <<EOF
\${ME} ${cmd_chain} - TODO: short desc

SYNOPSIS
    
    \${ME} ${cmd_chain} [-h]

DESCRIPTION
    
    TODO: long desc
EOF
}

${fn_header}_parse_args() {
    while [[ \$# -gt 0 ]]; do
        case "\$1" in
            -h|--help|help)
                ${fn_header}_help
                exit 0
                ;;
            *)
                error "${subcommand}" "unrecognized argument \\\`\$1\\\`"
                ;;
        esac
    done
}

do_${fn_header}() {
    ${fn_header}_parse_args \$@
}

EOT
}

driver_template_callback() {

    local subcmd_list="${fn_header^^}_SUPPORTED_SUBCOMMANDS"

    cat >$filename <<EOT
${fn_header}_short_help() {
    cat <<EOF
    ${subcommand}   TODO: short desc
EOF
}

${fn_header}_help() {
    cat <<EOF
\${ME} ${cmd_chain} - TODO: short desc

SYNOPSIS
    
    \${ME} ${cmd_chain} [-h]

DESCRIPTION
    
    TODO: long desc
EOF
    
    if [[ \${#${subcmd_list}[@]} -gt 0 ]]; then
        cat << EOF

SUBCOMMANDS
    
EOF
        for child in \${${subcmd_list}[@]}; do
            ${fn_header}_\${child}_short_help
        done
    fi
}

${fn_header}_parse_args() {

    # TODO: Replace with default behavior, if applicable
    [[ \$# -eq 0 ]] && exit 0

    case "\$1" in
        -h|--help|help)
            ${fn_header}_help
            exit 0
            ;;
        *)
            if grep -w -q "\$1" <<< "\${${subcmd_list}[@]}"; then
                CURRENT_SUBCOMMAND="\$1"
                shift # past subcommand
                do_${fn_header}_\${CURRENT_SUBCOMMAND} \$@
                exit \$?
            fi

            error "${subcommand}" "unrecognized argument \\\`\$1\\\`"
            ;;
    esac
}

do_${fn_header}() {
    ${fn_header}_parse_args \$@
}

EOT
}

instantiate_template() {

    local subcommand="$1"
    local parent_cmd_index="$2"
    local callback="$3"

    local filename="${subcommand}.sh"

    local cmd_chain="${PARENT_SUBCOMMANDS[@]::${parent_cmd_index}}"
    [[ -n "$cmd_chain" ]] && cmd_chain="${cmd_chain} "
    cmd_chain="${cmd_chain}${subcommand}"

    local fn_header="${cmd_chain// /_}"

    $callback
    
    echo "generated ${PWD}/$filename"
}

generate_subcommand_template() {
    local subcommand="$1"
    local parent_cmd_index="$2"

    instantiate_template "$subcommand" "$parent_cmd_index" "subcommand_template_callback"
}

generate_driver_template() {
    local subcommand="$1"
    local parent_cmd_index="$2"

    instantiate_template "$subcommand" "$parent_cmd_index" "driver_template_callback"
}

walk_subcommands() {

    local N=$(( ${#PARENT_SUBCOMMANDS[@]} - 1 ))
    
    for i in $(seq 0 $N); do

        local parent="${PARENT_SUBCOMMANDS[$i]}"

        # driver for this particular subcommand
        test -f "${parent}.sh" || generate_driver_template "$parent" "$i"

        # holding place for other children subcommands
        local subcmd_dir="${parent}.d"
        test -d $subcmd_dir || mkdir -p $subcmd_dir
        cd $subcmd_dir

    done
}

main() {
    parse_args $@
    
    mkdir -p ./subcmds
    cd ./subcmds
    
    # recurse into / make all parental holding dirs
    walk_subcommands

    # at this point, we have reached our destination directory,
    # so generate the template for the desired subcommand
    generate_subcommand_template "$SUBCOMMAND" "${#PARENT_SUBCOMMANDS[@]}"
}

main $@
