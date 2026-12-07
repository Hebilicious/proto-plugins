#!/usr/bin/env bash

set -euo pipefail

workspace_root="/tmp/proto-typst-e2e"
project_dir="${workspace_root}/project"
plugin_path="/workspace/plugins/typst/typst.toml"
version="0.15.1"
proto_bin="/root/.proto/bin/proto"

assert_eq() {
  local actual="$1"
  local expected="$2"
  local message="$3"

  if [[ "${actual}" != "${expected}" ]]; then
    echo "assertion failed: ${message}" >&2
    echo "expected: ${expected}" >&2
    echo "actual:   ${actual}" >&2
    exit 1
  fi
}

assert_contains() {
  local actual="$1"
  local needle="$2"
  local message="$3"

  if [[ "${actual}" != *"${needle}"* ]]; then
    echo "assertion failed: ${message}" >&2
    echo "expected to contain: ${needle}" >&2
    echo "actual: ${actual}" >&2
    exit 1
  fi
}

exec_in_tool() {
  "${proto_bin}" exec "typst@${version}" -- bash -lc "$1"
}

echo "preparing proto workspace"
rm -rf "${workspace_root}"
mkdir -p "${project_dir}"

cat > "${project_dir}/.prototools" <<EOF
[plugins]
typst = "file://${plugin_path}"
EOF

echo "${version}" > "${project_dir}/.typst-version"

cd "${project_dir}"

echo "trusting project config"
"${proto_bin}" trust "${project_dir}/.prototools"

echo "installing tool through proto"
"${proto_bin}" --log trace install typst "${version}"

echo "resolving installed paths"
typst_path="$("${proto_bin}" bin typst "${version}")"
bin_path="$("${proto_bin}" bin typst "${version}" --bin)"
shim_path="$("${proto_bin}" bin typst "${version}" --shim)"
exes_dir="$("${proto_bin}" bin typst "${version}" --dir exes)"
tool_dir="$(cd "$(dirname "${typst_path}")" && pwd)"

assert_eq "${typst_path}" "${tool_dir}/typst" "primary executable path"
assert_eq "${exes_dir}" "${tool_dir}" "primary executable directory"
assert_eq "${bin_path}" "/root/.proto/bin/typst" "linked binary path"
assert_eq "${shim_path}" "/root/.proto/shims/typst" "shim path"
assert_eq "$(readlink "${bin_path}")" "${typst_path}" "typst bin symlink target"

for path in \
  "${typst_path}" \
  "${bin_path}" \
  "${shim_path}"
do
  test -x "${path}"
done

echo "verifying shim registry"
grep -F '"typst"' /root/.proto/shims/registry.json >/dev/null

echo "verifying command execution through proto exec"
assert_contains "$(exec_in_tool 'command -v typst')" "/root/.proto/" "typst resolves within proto-managed paths"
assert_contains "$(exec_in_tool 'typst --version')" "typst ${version}" "typst reports expected version"

echo "verifying detection and PDF compilation through proto run"
"${proto_bin}" run typst -- --version | grep -F "typst ${version}"
printf '= Hello Typst\nCompiled via proto.\n' > "${project_dir}/hello.typ"
"${proto_bin}" run typst -- compile "${project_dir}/hello.typ" "${project_dir}/hello.pdf"
test -s "${project_dir}/hello.pdf"

echo "docker e2e passed"
