#!/bin/bash
#
# Formats and lints EggsaKit: swift-format, SwiftLint, a build of every target
# (tests included), and the license header.
#
# Outside CI it first formats in place (swift-format format, swiftlint --fix).
# Every lint tool runs strict, so a warning fails its step; the script keeps
# going and exits non-zero if any step failed.
#
#   FORMAT_ONLY=1      only format (skips lint and build)
#
# Stream/ is deliberately left out of every pass: it holds tests for types
# that don't exist yet (see Stream/ExpectedResults.swift).

# Keep running after a failed step; ERRORS counts them.
ERRORS=0

run_command() {
	"$@" || ERRORS=$((ERRORS + 1))
}

SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
PACKAGE_DIR="${SCRIPT_DIR}/.."

# Put the mise-pinned tools on PATH outside CI (CI uses jdx/mise-action).
# Skipped in Claude Code web sessions, which can't reach the GitHub API that
# mise's spm/aqua backends need.
if command -v mise >/dev/null 2>&1 && [ -z "$CI" ] \
	&& [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
	eval "$(mise -C "$PACKAGE_DIR" env -s bash)"
fi

# SwiftLint isn't available in Claude Code web sessions;
# swift-format ships with the toolchain, so formatting and the build still run.
if [ "${CLAUDE_CODE_REMOTE:-}" = "true" ]; then
	RUN_SWIFTLINT=0
	# The toolchain may expose only a `swift` symlink on PATH; put the
	# toolchain's bin directory (which holds swift-format) on PATH too.
	if ! command -v swift-format >/dev/null 2>&1 && command -v swift >/dev/null 2>&1; then
		SWIFT_TOOLCHAIN_BIN="$(dirname "$(readlink -f "$(command -v swift)")")"
		if [ -x "$SWIFT_TOOLCHAIN_BIN/swift-format" ]; then
			PATH="$SWIFT_TOOLCHAIN_BIN:$PATH"
			export PATH
		fi
	fi
else
	RUN_SWIFTLINT=1
fi

SWIFTFORMAT_FORMAT_OPTIONS="--configuration .swift-format"
SWIFTFORMAT_LINT_OPTIONS="--configuration .swift-format --strict"
SWIFTLINT_OPTIONS="--strict"

pushd "$PACKAGE_DIR" >/dev/null || exit

if [ -z "$CI" ]; then
	run_command swift-format format $SWIFTFORMAT_FORMAT_OPTIONS \
		--recursive --parallel --in-place Sources Tests
	if [ "$RUN_SWIFTLINT" -eq 1 ]; then
		run_command swiftlint --fix
	fi
fi

if [ -z "$FORMAT_ONLY" ]; then
	run_command swift-format lint --recursive --parallel \
		$SWIFTFORMAT_LINT_OPTIONS Sources Tests

	if [ "$RUN_SWIFTLINT" -eq 1 ]; then
		run_command swiftlint lint $SWIFTLINT_OPTIONS
	else
		echo "Skipping SwiftLint (Claude Code web session)."
	fi

	# The build jobs already compile everything in CI.
	if [ -z "$CI" ]; then
		run_command swift build --build-tests
	fi
fi

# Keeps each file's license header current (an existing header keeps its year).
for HEADER_DIR in Sources Tests; do
	"$PACKAGE_DIR/Scripts/header.sh" -d "$PACKAGE_DIR/$HEADER_DIR" \
		-c "Leo Dion" -o "BrightDigit" -p "EggsaKit"
done

popd >/dev/null || exit

if [ $ERRORS -gt 0 ]; then
	echo "Linting completed with $ERRORS error(s)"
	exit 1
else
	echo "Linting completed successfully"
	exit 0
fi
