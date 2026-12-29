#!/usr/bin/env bash

# Copyright 2026 The Bazel Authors. All rights reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# End to end tests for build_test.bzl.
#
# End to end tests of build_test.bzl cover verification that build_test tests
# fail when an action of a target under test fails.

# --- begin runfiles.bash initialization ---
set -euo pipefail
if [[ ! -d "${RUNFILES_DIR:-/dev/null}" && ! -f "${RUNFILES_MANIFEST_FILE:-/dev/null}" ]]; then
  if [[ -f "$0.runfiles_manifest" ]]; then
    export RUNFILES_MANIFEST_FILE="$0.runfiles_manifest"
  elif [[ -f "$0.runfiles/MANIFEST" ]]; then
    export RUNFILES_MANIFEST_FILE="$0.runfiles/MANIFEST"
  elif [[ -f "$0.runfiles/bazel_tools/tools/bash/runfiles/runfiles.bash" ]]; then
    export RUNFILES_DIR="$0.runfiles"
  fi
fi
if [[ -f "${RUNFILES_DIR:-/dev/null}/bazel_tools/tools/bash/runfiles/runfiles.bash" ]]; then
  source "${RUNFILES_DIR}/bazel_tools/tools/bash/runfiles/runfiles.bash"
elif [[ -f "${RUNFILES_MANIFEST_FILE:-/dev/null}" ]]; then
  source "$(grep -m1 "^bazel_tools/tools/bash/runfiles/runfiles.bash " \
            "$RUNFILES_MANIFEST_FILE" | cut -d ' ' -f 2-)"
else
  echo >&2 "ERROR: cannot find @bazel_tools//tools/bash/runfiles:runfiles.bash"
  exit 1
fi
# --- end runfiles.bash initialization ---

source "$(rlocation $TEST_WORKSPACE/tests/unittest.bash)" \
  || { echo "Could not source bazel_skylib/tests/unittest.bash" >&2; exit 1; }

function create_pkg() {
  local -r pkg="$1"
  mkdir -p "$pkg"
  cd "$pkg"

  cat > WORKSPACE <<EOF
workspace(name = 'bazel_skylib')
EOF

  cat > MODULE.bazel <<EOF
module(name = "my_test_workspace")

bazel_dep(name = "platforms", version = "0.0.10")
EOF

  mkdir -p lib rules
  touch lib/BUILD rules/BUILD
  ln -sf "$(rlocation $TEST_WORKSPACE/lib/dicts.bzl)" lib/dicts.bzl
  ln -sf "$(rlocation $TEST_WORKSPACE/lib/new_sets.bzl)" lib/new_sets.bzl
  ln -sf "$(rlocation $TEST_WORKSPACE/rules/build_test.bzl)" rules/build_test.bzl

  mkdir -p testdir
  cat > testdir/BUILD <<'EOF'
load("//rules:build_test.bzl", "build_test")

genrule(
    name = "action",
    srcs = ["input.txt"],
    outs = ["output.txt"],
    cmd = "grep good $< > $@ || { echo 'This action failed' >&2; exit 1; }",
)

build_test(
    name = "action_test",
    targets = [":action"],
)
EOF
}

function test_target_fails_after_cached_success() {
  local -r pkg="${FUNCNAME[0]}"
  create_pkg "$pkg"

  echo good > testdir/input.txt
  bazel test testdir:action_test >"$TEST_log" 2>&1 || fail "Expected test to pass"
  expect_log "PASSED"

  echo bad > testdir/input.txt
  if bazel test testdir:action_test >"$TEST_log" 2>&1; then
    fail "Expected test to fail"
  fi

  expect_log "This action failed"
  expect_log "FAILED TO BUILD"
}

cd "$TEST_TMPDIR"
run_suite "build_test test suite"
