#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${SPRUCEOS_TOKEN:-}" ]]; then
  echo "::error::pr_to_spruce is enabled, but the SPRUCEOS_TOKEN repository secret is not configured"
  exit 1
fi

source_dirs=("$@")
if [[ ${#source_dirs[@]} -eq 0 ]]; then
  echo "::error::No build output directories were provided"
  exit 1
fi

core_name=${CORE_NAME#Build }
if [[ "${USE_LATEST:-false}" == "true" || -z "${CORE_REF:-}" ]]; then
  source_revision=latest
else
  source_revision=$CORE_REF
fi
pr_title="Update $core_name to $source_revision"

core_version=""
for source_dir in "${source_dirs[@]}"; do
  [[ -d "$GITHUB_WORKSPACE/$source_dir" ]] || continue
  while IFS= read -r -d '' info_file; do
    core_version=$(awk -F= '
      /^[[:space:]]*display_version[[:space:]]*=/ { display = $2 }
      /^[[:space:]]*version[[:space:]]*=/ && !fallback { fallback = $2 }
      END {
        gsub(/^[ \t"]+|[ \t"]+$/, "", display)
        gsub(/^[ \t"]+|[ \t"]+$/, "", fallback)
        if (display && display != "Git") print display
        else if (fallback && fallback != "Git") print fallback
      }
    ' "$info_file")
    if [[ -n "$core_version" && "$core_version" != "Git" ]]; then
      break 2
    fi
    core_version=""
  done < <(find "$GITHUB_WORKSPACE/$source_dir" -type f -path '*/info/*.info' -print0 | sort -z)
done
if [[ -n "$core_version" ]]; then
  pr_title+=" ($core_version)"
fi

git clone --depth 1 --branch Development https://github.com/spruceUI/spruceOS.git spruceOS
cd spruceOS
for directory in cores cores64 info; do
  mkdir -p "RetroArch/.retroarch/$directory"
done
mkdir -p BIOS

copied=0
for source_dir in "${source_dirs[@]}"; do
  [[ -d "$GITHUB_WORKSPACE/$source_dir" ]] || continue
  while IFS= read -r -d '' file; do
    relative=${file#"$GITHUB_WORKSPACE/$source_dir"/}
    case "/$relative" in
      */cores/*) component=cores ;;
      */cores64/*) component=cores64 ;;
      */info/*) component=info ;;
      */BIOS/*) component=BIOS ;;
      *) continue ;;
    esac
    filename=${relative##*/}
    case "$component:$filename" in
      cores:*.so|cores64:*.so|info:*.info) ;;
      BIOS:gamate_bios_swk.bin) ;;
      *) continue ;;
    esac
    if [[ "$component" == "BIOS" ]]; then
      target="BIOS/$filename"
    else
      target="RetroArch/.retroarch/$component/$filename"
    fi
    if ! cmp -s "$file" "$target" 2>/dev/null; then
      cp "$file" "$target"
      copied=$((copied + 1))
    fi
  done < <(find "$GITHUB_WORKSPACE/$source_dir" -type f -print0)
done

if [[ "$copied" -eq 0 ]]; then
  echo "No new core components differ from spruceOS Development; skipping PR."
  exit 0
fi

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add RetroArch/.retroarch/cores RetroArch/.retroarch/cores64 RetroArch/.retroarch/info BIOS
if git diff --cached --quiet; then
  echo "No component changes to propose; skipping PR."
  exit 0
fi

core_slug=$(printf '%s' "$core_name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9._-]+/-/g; s/^-+//; s/-+$//')
branch="cores-spruce/${GITHUB_RUN_ID}-${core_slug}-${GITHUB_RUN_ATTEMPT}"
git checkout -b "$branch"
git commit -m "$pr_title"
export GH_TOKEN="$SPRUCEOS_TOKEN"
gh auth setup-git --hostname github.com
git push origin "$branch"
gh pr create \
  --repo spruceUI/spruceOS \
  --base Development \
  --head "$branch" \
  --title "$pr_title" \
  --body "Updates core libraries and metadata from [${GITHUB_REPOSITORY}](${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}) build run ${GITHUB_RUN_ID}."
