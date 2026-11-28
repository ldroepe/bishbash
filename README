
# bishbash

`bishbash` is a pure-bash CLI generator, for when you want to write some utility
functionality, but don't want to bust out the big guns.

Very frequently when I'm working on some sort of project, I'll find myself
writing quick wrapper utility functionality -- listing relevant files, or getting
version information from some pieces of software, etc. In the course of writing
those utilities, I find myself writing arg parsing loops over and over again. So,
this project was born.

It's a pure bash implementation of a CLI generator, so that you can create
commands and subcommands, and hooks into whatever you would like. The default
templates provide a starting implementation for what you would like to go and
implement, based on my own preferences and styles as I've been doing this exact
task over the years.

This project is intended to be cloned onto whatever target machine you're working
on, and directly modified in source. This repo exists as a starting point for you
to modify whatever you need, but once you've started modifying things, the
utility of this repo has already gone away.

# Directory structure

This framework assumes a specific directory structure to implement its
functionality:

```
root-dir
|- utils.sh
|- driver.sh
|- subcmds
    |- <subcmd-one>.sh
    |- <subcmd-one>.d
        |- <child-subcmd-one>.sh
        |- <child-subcmd-two>.sh
    |- <subcmd-two>.sh
    |- <subcmd-two>.d
        |- <child-subcmd-three>.sh
        |- <child-subcmd-four>.sh
```

Implementations of functionality (e.g., `podman ps`) live in a shell script
somewhere within the `subcmds` directory (generated automatically via the
`new_subcommand.sh` script -- see Usage below). Any subcommand which _itself_
has subcommands (referred to in the source code as "child subcommands"), will
place those implementations within a subdirectory called `<subcmd>.d`, where
`<subcmd>` is the name of the subcommand _itself_ having child subcommands.

For example, the `podman` command contains the `image` subcommand. The
implementation of `podman image` is expected to be in `subcmds/image.sh`.
However, `podman image` itself has subcommands (e.g., `podman image build`,
`podman image list`, etc.). The implementation of each of _those_ subcommands,
could be found within the `image.d` directory. In this example, you'd end up
with something like this:

```
subcmds
|- image.sh
|- image.d
    |- list.sh
    |- build.sh
```

# Usage

There are two main points of usage of the framework:

1. The `new_subcommand.sh` script

2. The `build.sh` script.

## Generating new subcommands

When you would like to add a new subcommand to the CLI you're building, you
should run the `new_subcommand.sh` script. This script will generate the
necessary templates that you need in order to more quickly write the
functionality that you're actually looking for.

## Building

To build the final CLI, run the `build.sh` script. This script will combine
together all the shell scripts within the `subcmds` subdirectory, along with the
handful of pre-written scripts at the project root, and produce a single bash
script that can be deployed on whatever target host you're actually doing your
work on.

## The other files in the repo

The other files provided in the repo are as follows:

1. `utils.sh` : This file is a collection of utility functions that will be made
available to every subcommand. If you have functionality that is common across
many different subcommands, put it here.

2. `driver.sh` : This file is the entrypoint into the whole CLI, and will be
the last file inserted into the final executable. You shouldn't have to modify
this unless you want custom startup behavior.
