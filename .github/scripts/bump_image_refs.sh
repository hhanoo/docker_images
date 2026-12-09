#!/usr/bin/env bash
# =============================================================================
# 외부 이미지의 source_ref 를 소스 저장소의 최신 릴리즈로 갱신
#
# 사용법: bash bump_image_refs.sh <저장소 루트> <요약 파일>
#   - .github/docker-images.json 의 source_ref, README.md, project/README.md 를 수정
#   - 뒤처진 항목이 있을 때만 요약 파일에 표를 씀 (바뀐 것이 있는지는 요약 파일이 비었는지로 판단)
#   - 환경 변수 FAILED_FILE 이 있으면 조회에 실패한 source_repo 를 한 줄씩 덧붙임 (기본 /dev/null)
#   - 인증은 호출하는 쪽의 GH_TOKEN, 종료 코드는 0, 단 조회 대상이 있는데 전부 실패하면 1 (PR 정리 전에 워크플로를 실패시킴)
# =============================================================================
set -euo pipefail

ROOT="$1"
SUMMARY="$2"
JSON="${ROOT}/.github/docker-images.json"
: > "${SUMMARY}"
targets=0
ok=0

# sed 정규식용 이스케이프
esc() { printf '%s' "$1" | sed 's/[][\.*^$/]/\\&/g'; }

while IFS=$'\t' read -r tag repo old; do
  targets=$((targets + 1))
  if ! new=$(gh api "repos/${repo}/releases/latest" --jq .tag_name 2> /dev/null) || [[ -z "${new}" ]]; then
    echo "[WARN] ${repo}: latest release lookup failed"
    echo "${repo}" >> "${FAILED_FILE:-/dev/null}"
    continue
  fi
  ok=$((ok + 1))
  [[ "${new}" == "${old}" ]] && continue

  # ---- json, README 표 갱신 ----
  jq --indent 2 --arg r "${repo}" --arg n "${new}" \
    '(.[] | select(.source_repo == $r)).source_ref = $n' "${JSON}" > "${JSON}.tmp"
  mv "${JSON}.tmp" "${JSON}"
  sed -i "/($(esc "https://github.com/${repo}"))/ s/ $(esc "${old}") / ${new} /" "${ROOT}/README.md"
  sed -i "/\`$(esc "${tag}")\`/ s/ $(esc "${old}") / ${new} /" "${ROOT}/project/README.md"
  for f in README.md project/README.md; do
    # project/README.md 는 tag, README.md 는 저장소 링크로 행을 찾음
    key="${tag}"
    [[ "${f}" == README.md ]] && key="github.com/${repo})"
    grep -F -- "${key}" "${ROOT}/${f}" | grep -qF " ${new} " || echo "[WARN] ${f}: row for ${tag} not updated"
  done

  # ---- 요약 ----
  [[ -s "${SUMMARY}" ]] || printf '| 이미지 | 이전 | 새 버전 | 릴리즈 |\n| --- | --- | --- | --- |\n' > "${SUMMARY}"
  echo "| ${tag} | ${old} | ${new} | https://github.com/${repo}/releases/tag/${new} |" >> "${SUMMARY}"
done < <(jq -r '.[] | select(.source_repo) | [.tag, .source_repo, .source_ref] | @tsv' "${JSON}")

if ((targets > 0 && ok == 0)); then
  echo "[ERROR] All latest release lookups failed"
  exit 1
fi
