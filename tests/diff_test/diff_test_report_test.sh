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

# Runs a passing diff_test's script as Bazel would and checks the JUnit report
# it writes to $XML_OUTPUT_FILE, with the target's label escaped for XML.

set -euo pipefail

report="$TEST_TMPDIR/report.xml"
XML_OUTPUT_FILE="$report" TEST_TARGET='//pkg:a&b<"c">' "$1"

expected='<testcase name="//pkg:a&amp;b&lt;&quot;c&quot;&gt;" status="run"></testcase>'
if ! grep -qF "$expected" "$report"; then
  echo >&2 "expected a passing testcase in the report, got:"
  cat >&2 "$report"
  exit 1
fi
