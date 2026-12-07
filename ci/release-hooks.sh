#!/usr/bin/env bash
set -euo pipefail

readonly package=golem-fleet
readonly version_pattern='^version = ".*"$'

refuse() {
  if [[ ${GITHUB_ACTIONS-} == true ]]; then
    printf '::error::%s\n' "$*" >&2
  else
    printf 'refusing to release: %s\n' "$*" >&2
  fi
  return 1
}

pypi_status() {
  curl --silent --output /dev/null --write-out '%{http_code}' \
    "https://pypi.org/pypi/$package/${1#v}/json"
}

assert_ready() {
  (($(grep -cE "$version_pattern" pyproject.toml) == 1)) \
    || refuse "pyproject.toml must have exactly one 'version = \"...\"' line"
  command -v uv >/dev/null 2>&1 || refuse 'uv is missing -- run release inside devenv shell'
}

assert_unpublished() {
  local version=${1-} status
  status=$(pypi_status "$version") || true
  case $status in
    404) return 0 ;;
    200) refuse "$package ${version#v} is already on PyPI" ;;
    *) refuse "PyPI answered ${status:-nothing} for $package ${version#v}" ;;
  esac
}

describe() {
  printf '%-9s %s\n' pypi "https://pypi.org/project/$package/${1#v}/"
}

set_version() {
  assert_ready
  uv version "${1#v}" --no-sync >/dev/null
  printf 'pyproject.toml\nuv.lock\n'
}

case ${1-} in
  assert-ready) assert_ready ;;
  assert-unpublished) assert_unpublished "${2-}" ;;
  describe) describe "${2-}" ;;
  set-version) set_version "${2-}" ;;
  *)
    printf 'usage: release-hooks {assert-ready|assert-unpublished|describe|set-version} ARGUMENT\n' >&2
    exit 2
    ;;
esac
