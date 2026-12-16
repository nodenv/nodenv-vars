# shellcheck shell=bash

load ../node_modules/bats-support/load
load ../node_modules/bats-assert/load

setup() {
  # unset all NODENV_ vars (e.g. NODENV_HOOK_PATH when run via an npm shim)
  local nodenv_var
  for nodenv_var in $(env 2>/dev/null | grep '^NODENV_' | cut -d= -f1); do
    unset "$nodenv_var"
  done

  PATH=/usr/bin:/bin:/usr/sbin:/sbin
  PATH="${BATS_TEST_DIRNAME}/../node_modules/.bin:$PATH"
  PATH="${BATS_TEST_DIRNAME}/../bin:$PATH"
  export PATH

  export NODENV_ROOT="${BATS_TEST_TMPDIR}/root"
  export NODENV_HOOK_PATH="${BATS_TEST_DIRNAME}/../etc/nodenv.d"

  PROJECT_DIR="${BATS_TEST_TMPDIR}/project"
  mkdir -p "$NODENV_ROOT" "$PROJECT_DIR"
  cd "$PROJECT_DIR" || return 1
}

# write stdin to the given vars file, creating its directory
vars_file() {
  mkdir -p "$(dirname "$1")"
  cat >"$1"
}

# eval `nodenv vars` in a subshell and print the named variables
eval_vars() {
  local name
  eval "$(nodenv vars)"
  for name; do
    echo "${name}=${!name-<unset>}"
  done
}
