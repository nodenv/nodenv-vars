# nodenv-vars

A [nodenv][] plugin to set global and project-specific environment variables.

[![Tests](https://img.shields.io/github/actions/workflow/status/nodenv/nodenv-vars/test.yml?label=tests&logo=github)](https://github.com/nodenv/nodenv-vars/actions/workflows/test.yml)
[![Latest GitHub Release](https://img.shields.io/github/v/release/nodenv/nodenv-vars?label=github&logo=github&sort=semver)](https://github.com/nodenv/nodenv-vars/releases/latest)
[![Latest Homebrew Release](<https://img.shields.io/badge/dynamic/regex?label=homebrew-nodenv&logo=homebrew&logoColor=white&url=https%3A%2F%2Fraw.githubusercontent.com%2Fnodenv%2Fhomebrew-nodenv%2Frefs%2Fheads%2Fmain%2FFormula%2Fnodenv-vars.rb&search=archive%2Frefs%2Ftags%2Fv(%3F%3Cversion%3E%5Cd%2B.*).tar.gz&replace=v%24%3Cversion%3E>)](https://github.com/nodenv/homebrew-nodenv/blob/main/Formula/nodenv-vars.rb)
[![Latest npm Release](https://img.shields.io/npm/v/@nodenv/nodenv-vars?logo=npm&logoColor=white)](https://www.npmjs.com/package/@nodenv/nodenv-vars/v/latest)

<!-- toc -->

- [Installation](#installation)
- [Usage](#usage)
- [Credits](#credits)

<!-- tocstop -->

## Installation

### Installing with Git

```console
git clone https://github.com/nodenv/nodenv-vars.git "$(nodenv root)"/plugins/nodenv-vars
```

### Installing with Homebrew

MacOS users can install [many nodenv
plugins](https://github.com/nodenv/homebrew-nodenv) with
[Homebrew](https://brew.sh).

_This is the recommended method of installation if you installed nodenv with
Homebrew._

```console
brew tap nodenv/nodenv
brew install nodenv-vars
```

## Usage

Define environment variables in an `.nodenv-vars` file in your project,
one variable per line, in the format `VAR=value`. For example:

```dotenv
HUBOT_CAMPFIRE_ACCOUNT=nodenv
HUBOT_CAMPFIRE_TOKEN=somerandomtoken
HUBOT_CAMPFIRE_ROOMS=some,campfire,rooms
```

You can perform variable substitution with the traditional `$`
syntax. For example, to append to `HUBOT_CAMPFIRE_ROOMS`:

```dotenv
HUBOT_CAMPFIRE_ROOMS=$HUBOT_CAMPFIRE_ROOMS:some,extra,rooms
```

You may also have conditional variable assignments, such that a
variable will **only** be set if it is not already defined or is blank:

```dotenv
USER_ID?=OiNutter
```

In the above case, `USER_ID` will only be set if `$USER_ID` is
currently empty (i.e., if `[ -z "$USER_ID" ]` is true).

Spaces are allowed in values; quoting is not necessary. Expansion and
command substitution are not allowed. Lines beginning with `#` or any
lines not in the format VAR=value will be ignored.

Variables specified in the `$(nodenv root)/vars` file will be set
first. Then variables specified in `.nodenv-vars` files in any parent
directories of the current directory will be set. Variables from the
`.nodenv-vars` file in the current directory are set last.

Use the `nodenv vars` command to print all environment variables in the
order they'll be set.

Use `nodenv vars --check` to list the vars files that apply to the current
directory and find lines in them that won't be set as written:
lines that aren't `VAR=value` assignments (e.g. `export VAR=value`),
quoted values (the quotes become part of the value), and command
substitution (which isn't performed). It exits non-zero if it finds any.
Problems go to stdout; each file read is listed on stderr.
The same check is provided as a `doctor` hook (see `nodenv hooks doctor`).

## Credits

Forked from [Sam Stephenson](https://github.com/sstephenson)'s
[rbenv-vars](https://github.com/rbenv/rbenv-vars) by [Will
McKenzie](https://github.com/oinutter) and modified for nodenv.

[nodenv]: https://github.com/nodenv/nodenv
