checkout_source() {
  local repo="$1" pinned_commit="$2" pinned_tree="$3"
  if [[ "${USE_LATEST:-false}" == "true" ]]; then
    git -C "$repo" remote set-head origin --auto >/dev/null
    local latest_ref
    latest_ref=$(git -C "$repo" symbolic-ref --short refs/remotes/origin/HEAD)
    git -C "$repo" checkout -q --detach "$latest_ref"
  else
    git -C "$repo" checkout -q "$pinned_commit"
    if [[ "$pinned_tree" != "-" ]]; then
      test "$(git -C "$repo" rev-parse 'HEAD^{tree}')" = "$pinned_tree"
    fi
  fi
}

update_submodules() {
  local repo="$1"
  shift
  if [[ "${USE_LATEST:-false}" == "true" ]]; then
    git -C "$repo" submodule update --remote --init --recursive "$@"
  else
    git -C "$repo" submodule update --init --recursive "$@"
  fi
}
