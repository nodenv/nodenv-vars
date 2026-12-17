#!/usr/bin/env bats

load test_helper

bats_require_minimum_version 1.5.0

@test "--check is listed in completions" {
  run nodenv vars --complete

  assert_success
  assert_line -- "--check"
}

@test "--check succeeds silently without any vars files" {
  run --separate-stderr nodenv vars --check

  assert_success
  assert_output ""
  assert_stderr ""
}

@test "--check lists every file read on stderr when every line will be set as written" {
  vars_file "${NODENV_ROOT}/vars" <<<"GLOBAL=ok"
  vars_file .nodenv-vars <<'VARS'
# a comment

  INDENTED=ok
SPACES=a b c
SUBST=$HOME/${USER}
COND?=default
VARS

  run --separate-stderr nodenv vars --check

  assert_success
  assert_output ""
  assert_stderr "# ${NODENV_ROOT}/vars
# ${PWD}/.nodenv-vars"
}

@test "--check reports lines that aren't assignments" {
  vars_file .nodenv-vars <<VARS
export EXPORTED=1
SPACED = 2
not an assignment
VARS

  run --separate-stderr nodenv vars --check

  assert_failure
  assert_output "${PWD}/.nodenv-vars:1: ignored; not a NAME=value assignment: export EXPORTED=1
${PWD}/.nodenv-vars:2: ignored; not a NAME=value assignment: SPACED = 2
${PWD}/.nodenv-vars:3: ignored; not a NAME=value assignment: not an assignment"
  assert_stderr "# ${PWD}/.nodenv-vars"
}

@test "--check reports quoted values" {
  vars_file .nodenv-vars <<VARS
DOUBLE="two"
SINGLE='one'
INNER=it's "fine"
VARS

  run --separate-stderr nodenv vars --check

  assert_failure
  assert_output "${PWD}/.nodenv-vars:1: quotes are kept as part of the value: DOUBLE=\"two\"
${PWD}/.nodenv-vars:2: quotes are kept as part of the value: SINGLE='one'"
}

@test "--check reports command substitution" {
  vars_file .nodenv-vars <<'VARS'
PARENS=$(date)
TICKS=`date`
VARS

  run --separate-stderr nodenv vars --check

  assert_failure
  assert_output "${PWD}/.nodenv-vars:1: command substitution is not performed: PARENS=\$(date)
${PWD}/.nodenv-vars:2: command substitution is not performed: TICKS=\`date\`"
}

@test "--check reports every applicable file and the final line without a newline" {
  vars_file "${NODENV_ROOT}/vars" <<<"export GLOBAL=1"
  printf 'OK=1\nLOCAL="2"' >.nodenv-vars

  run --separate-stderr nodenv vars --check

  assert_failure
  assert_output "${NODENV_ROOT}/vars:1: ignored; not a NAME=value assignment: export GLOBAL=1
${PWD}/.nodenv-vars:2: quotes are kept as part of the value: LOCAL=\"2\""
  assert_stderr "# ${NODENV_ROOT}/vars
# ${PWD}/.nodenv-vars"
}

@test "doctor hook is discoverable and runs --check" {
  vars_file .nodenv-vars <<<"export FOO=1"

  run nodenv hooks doctor
  assert_success
  assert_output "${NODENV_HOOK_PATH}/doctor/nodenv-vars.bash"

  run --separate-stderr bash -c "source '${NODENV_HOOK_PATH}/doctor/nodenv-vars.bash'"
  assert_failure
  assert_output "${PWD}/.nodenv-vars:1: ignored; not a NAME=value assignment: export FOO=1"
  assert_stderr ""
}
