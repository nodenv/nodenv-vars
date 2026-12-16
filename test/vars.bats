#!/usr/bin/env bats

load test_helper

@test "--version prints the plugin version" {
  run nodenv vars --version

  assert_success
  assert_output --regexp '^nodenv-vars [0-9]+\.[0-9]+\.[0-9]+'
}

@test "--complete lists options" {
  run nodenv vars --complete

  assert_success
  assert_output -- "--version"
}

@test "unknown arguments print usage and fail" {
  run nodenv vars --bogus

  assert_failure
  assert_output --partial "Usage: nodenv vars"
}

@test "prints nothing without any vars files" {
  run nodenv vars

  assert_success
  assert_output ""
}

@test "prints the vars file as an eval-able script" {
  vars_file .nodenv-vars <<<"FOO=bar"

  run nodenv vars

  assert_success
  assert_output "# ${PWD}/.nodenv-vars
export FOO='bar'"
}

@test "reads the global vars file" {
  vars_file "${NODENV_ROOT}/vars" <<<"FOO=global"

  run nodenv vars

  assert_success
  assert_output "# ${NODENV_ROOT}/vars
export FOO='global'"
}

@test "orders global, then parent, then current directory files" {
  vars_file "${NODENV_ROOT}/vars" <<<"ORDER=global"
  vars_file "${PROJECT_DIR}/.nodenv-vars" <<<"ORDER=parent"
  vars_file "${PROJECT_DIR}/sub/.nodenv-vars" <<<"ORDER=current"
  cd sub

  run nodenv vars

  assert_success
  assert_output "# ${NODENV_ROOT}/vars
export ORDER='global'

# ${PROJECT_DIR}/.nodenv-vars
export ORDER='parent'

# ${PROJECT_DIR}/sub/.nodenv-vars
export ORDER='current'"

  run eval_vars ORDER
  assert_output "ORDER=current"
}

@test "finds vars files from NODENV_DIR" {
  vars_file "${BATS_TEST_TMPDIR}/other/.nodenv-vars" <<<"FOO=other"
  vars_file .nodenv-vars <<<"FOO=pwd"

  NODENV_DIR="${BATS_TEST_TMPDIR}/other" run nodenv vars

  assert_success
  assert_output "# ${BATS_TEST_TMPDIR}/other/.nodenv-vars
export FOO='other'"
}

@test "falls back to PWD when NODENV_DIR has no vars files" {
  mkdir -p "${BATS_TEST_TMPDIR}/other"
  vars_file .nodenv-vars <<<"FOO=pwd"

  NODENV_DIR="${BATS_TEST_TMPDIR}/other" run nodenv vars

  assert_success
  assert_output "# ${PWD}/.nodenv-vars
export FOO='pwd'"
}

@test "reads a final line without a trailing newline" {
  printf 'FOO=bar' >.nodenv-vars

  run eval_vars FOO

  assert_output "FOO=bar"
}

@test "ignores comments and lines that aren't assignments" {
  vars_file .nodenv-vars <<VARS
# FOO=comment
not an assignment
1FOO=invalid name
  FOO=indented
VARS

  run nodenv vars

  assert_success
  assert_output "# ${PWD}/.nodenv-vars
export FOO='indented'"
}

@test "allows spaces and quotes in values without quoting" {
  vars_file .nodenv-vars <<VARS
SPACES=a b  c
QUOTES=it's "quoted"
VARS

  run eval_vars SPACES QUOTES

  assert_output "SPACES=a b  c
QUOTES=it's \"quoted\""
}

@test "substitutes \$VAR and \${VAR}" {
  vars_file .nodenv-vars <<'VARS'
BASE=base
PLAIN=$BASE/plain
BRACED=${BASE}braced
VARS

  run eval_vars PLAIN BRACED

  assert_output "PLAIN=base/plain
BRACED=basebraced"
}

@test "substitutes variables set by earlier files" {
  vars_file "${NODENV_ROOT}/vars" <<<"ROOMS=global"
  # shellcheck disable=SC2016 # literal $ on purpose
  vars_file .nodenv-vars <<<'ROOMS=$ROOMS:project'

  run eval_vars ROOMS

  assert_output "ROOMS=global:project"
}

@test "does not perform command substitution" {
  vars_file .nodenv-vars <<'VARS'
CMD=$(echo nope)
TICKS=`echo nope`
VARS

  run eval_vars CMD TICKS

  # shellcheck disable=SC2016 # literal $ on purpose
  assert_output 'CMD=$(echo nope)
TICKS=`echo nope`'
}

@test "escaped dollar signs and backslashes are literal" {
  vars_file .nodenv-vars <<'VARS'
DOLLAR=\$HOME
BACKSLASH=a\\b
VARS

  run eval_vars DOLLAR BACKSLASH

  # shellcheck disable=SC2016 # literal $ on purpose
  assert_output 'DOLLAR=$HOME
BACKSLASH=a\b'
}

@test "?= only sets variables that are unset or empty" {
  vars_file .nodenv-vars <<VARS
SET?=default
EMPTY?=default
UNSET?=default
VARS

  SET=existing EMPTY="" run eval_vars SET EMPTY UNSET

  assert_output "SET=existing
EMPTY=default
UNSET=default"
}

@test "exec hook exports vars to the executed command" {
  vars_file .nodenv-vars <<<"FOO=from-vars"

  NODENV_VERSION=system run nodenv exec env

  assert_success
  assert_line "FOO=from-vars"
}
