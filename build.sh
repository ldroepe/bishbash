#!/usr/bin/env bash

EXE_NAME="$(grep PROJECT_NAME= ./driver.sh | cut -d '"' -f 2)"
SUBCOMMAND_ROOT_DIR="${PWD}/subcmds"
INTERPRETER="bash"

add_shebang() {
    echo "#!/usr/bin/env $INTERPRETER" >> $EXE_NAME
    echo "" >> $EXE_NAME
}

add_utils() {
    cat ${PWD}/utils.sh >> $EXE_NAME
}

add_prefix() {
    add_shebang
    add_utils
}

supported_subcommands() {
    ls ${1}/*.sh | xargs basename -a -s .sh | paste -sd ' '
}

add_supported_subcommands() {
    local subcmd_directory="$1"
    local command_header="$2"
    
    local var_name="SUPPORTED_SUBCOMMANDS"
    [[ -n "$command_header" ]] && var_name="${command_header}_${var_name}"
    
    echo "${var_name}=($(supported_subcommands "$subcmd_directory"))" >> $EXE_NAME
    echo "" >> $EXE_NAME
}

# we want to make sure that all child subcommands are included before the
# parent subcommand so that all functions used by the driver are already defined
depth_first_build() {
    
    local dir="$1"

    # Positional arguments are being used here as a stack to hold the hierarchy
    # of subcommands
    shift
    local command_chain="${@}"
    command_chain="${command_chain// /_}"
    command_chain="${command_chain^^}"
    [[ -n "$command_chain" ]] && command_chain="${command_chain}_"

    local found_subcommands=(${dir}/*.sh)

    for subcmd_path in ${found_subcommands[@]}; do

        local subcmd_path_base=${subcmd_path%.*}
        local subcmd_directory="${subcmd_path_base}.d"
        local subcmd="${subcmd_path_base##*/}"

        command_chain="${command_chain}${subcmd^^}"

        if [[ -d "$subcmd_directory" ]]; then
            # perform the recursive call in a subshell so that the assignment
            # in the next function call doesn't clobber the current value of
            # `subcmd_path`
            (depth_first_build "$subcmd_directory" $@ $subcmd)
            add_supported_subcommands "$subcmd_directory" "$command_chain"
        fi
        cat $subcmd_path >> $EXE_NAME

    done
}

add_driver() {
    add_supported_subcommands "${SUBCOMMAND_ROOT_DIR}"
    cat "${PWD}/driver.sh" >> $EXE_NAME
}

add_postfix() {
    add_driver
}

finalize() {
    chmod +x $EXE_NAME
}

main() {

    [[ -f $EXE_NAME ]] && rm $EXE_NAME

    add_prefix
    depth_first_build "${SUBCOMMAND_ROOT_DIR}"
    add_postfix

    finalize
}

main
