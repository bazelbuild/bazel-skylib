# This package aids testing the 'diff_test' rule.

load("@rules_shell//shell:sh_test.bzl", "sh_test")
load("//rules:diff_test.bzl", "diff_test")

package(
    default_applicable_licenses = ["//:license"],
    default_testonly = 1,
)

licenses(["notice"])

sh_test(
    name = "diff_test_tests",
    srcs = ["diff_test_tests.sh"],
    data = [
        "//rules:diff_test",
        "//tests:unittest.bash",
    ],
    # Test marked local because it uses bazel.
    tags = ["local"],
    deps = ["@bazel_tools//tools/bash/runfiles"],
)

diff_test(
    name = "same_src_src",
    file1 = "a.txt",
    file2 = "aa.txt",
)

diff_test(
    name = "same_src_gen",
    file1 = "a.txt",
    file2 = "a-gen.txt",
)

diff_test(
    name = "same_gen_gen",
    file1 = "a-gen.txt",
    file2 = "aa-gen.txt",
)

genrule(
    name = "gen",
    outs = [
        "a-gen.txt",
        "aa-gen.txt",
    ],
    cmd = "echo -n 'potato' > $(execpath a-gen.txt) && echo -n 'potato' > $(execpath aa-gen.txt)",
)

# A passing diff_test writes its own JUnit report, so Bazel need not generate one.
sh_test(
    name = "diff_test_report_test",
    srcs = ["diff_test_report_test.sh"],
    args = ["$(rootpath :same_src_src)"],
    data = [":same_src_src"],
    # On Windows the test is a batch file that writes no report.
    target_compatible_with = select({
        "@platforms//os:windows": ["@platforms//:incompatible"],
        "//conditions:default": [],
    }),
)
