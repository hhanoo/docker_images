#!/usr/bin/env bash
# =============================================================================
# bump_image_refs.sh 시험: 가짜 gh 로 저장소별 최신 릴리즈를 흉내냄 (네트워크 없음)
# 실행: bash .github/scripts/test_bump_image_refs.sh
# =============================================================================
# shellcheck disable=SC2329  # 시험 함수는 $1 로 간접 호출됨
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${HERE}/../.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

# ---- 가짜 gh: FAKE_GH_MAP 의 "<저장소> <태그|fail>" 줄을 조회 ----
mkdir -p "${WORK}/bin"
cat > "${WORK}/bin/gh" <<'GH'
#!/usr/bin/env bash
repo=$(printf '%s\n' "$@" | sed -n 's#^repos/\(.*\)/releases/latest$#\1#p')
ans=$(awk -v r="${repo}" '$1 == r {print $2}' "${FAKE_GH_MAP}")
[[ -n "${ans}" && "${ans}" != fail ]] || exit 1
echo "${ans}"
GH
chmod +x "${WORK}/bin/gh"
export PATH="${WORK}/bin:${PATH}"

# ---- 임시 저장소 사본 생성, 모든 저장소가 현재 ref 인 응답표 작성 ----
setup() {
  T="${WORK}/$1"
  mkdir -p "${T}/.github" "${T}/project"
  cp "${ROOT}/.github/docker-images.json" "${T}/.github/"
  cp "${ROOT}/README.md" "${T}/"
  cp "${ROOT}/project/README.md" "${T}/project/"
  export FAKE_GH_MAP="${T}/map"
  jq -r '.[] | select(.source_repo) | "\(.source_repo) \(.source_ref)"' \
    "${T}/.github/docker-images.json" > "${FAKE_GH_MAP}"
  SUMMARY="${T}/summary.md"
  : > "${SUMMARY}"
}

run() { bash "${HERE}/bump_image_refs.sh" "${T}" "${SUMMARY}" 2>&1 | tee "${T}/out.log" > /dev/null; }

same() { cmp -s "${ROOT}/$1" "${T}/$1"; }

test_no_change() {
  setup no_change
  run
  same .github/docker-images.json && same README.md && same project/README.md
  [[ ! -s "${SUMMARY}" ]]
}

test_bumps_one() {
  setup bumps_one
  sed -i 's#^hhanoo/AprilTag_Pose_ROS2 .*#hhanoo/AprilTag_Pose_ROS2 v3.5.0#' "${FAKE_GH_MAP}"
  run
  # json: 그 항목만 변경
  [[ "$(jq -r '.[] | select(.source_repo == "hhanoo/AprilTag_Pose_ROS2") | .source_ref' "${T}/.github/docker-images.json")" == v3.5.0 ]]
  [[ "$(diff "${ROOT}/.github/docker-images.json" "${T}/.github/docker-images.json" | grep -c '^>')" == 1 ]]
  # README: 그 줄만 변경
  [[ "$(diff "${ROOT}/README.md" "${T}/README.md" | grep -c '^>')" == 1 ]]
  grep -q 'AprilTag_Pose_ROS2.*v3.5.0' "${T}/README.md"
  [[ "$(diff "${ROOT}/project/README.md" "${T}/project/README.md" | grep -c '^>')" == 1 ]]
  grep -q 'apriltag-pose-ros2-humble.*v3.5.0' "${T}/project/README.md"
  # 요약
  grep -q '^| 이미지 | 이전 | 새 버전 | 릴리즈 |' "${SUMMARY}"
  grep -q 'v3.4.1' "${SUMMARY}" && grep -q 'v3.5.0' "${SUMMARY}"
  grep -q 'https://github.com/hhanoo/AprilTag_Pose_ROS2/releases/tag/v3.5.0' "${SUMMARY}"
}

test_skips_failed_lookup() {
  setup skips_failed
  sed -i 's#^hhanoo/POC_Daekeum .*#hhanoo/POC_Daekeum fail#; s#^hhanoo/Gripper_manager .*#hhanoo/Gripper_manager v1.2.0#' "${FAKE_GH_MAP}"
  export FAILED_FILE="${T}/failed.txt"
  run
  grep -q '\[WARN\] hhanoo/POC_Daekeum' "${T}/out.log"
  [[ "$(jq -r '.[] | select(.source_repo == "hhanoo/POC_Daekeum") | .source_ref' "${T}/.github/docker-images.json")" == v2.0.0 ]]
  [[ "$(jq -r '.[] | select(.source_repo == "hhanoo/Gripper_manager") | .source_ref' "${T}/.github/docker-images.json")" == v1.2.0 ]]
  grep -q 'POC_Daekeum.*v2.0.0' "${T}/README.md"
  [[ "$(cat "${FAILED_FILE}")" == hhanoo/POC_Daekeum ]]
}

test_fails_when_all_lookups_fail() {
  setup all_fail
  sed -i 's# .*# fail#' "${FAKE_GH_MAP}"
  rc=0
  run || rc=$?
  [[ "${rc}" == 1 ]]
  grep -q '\[ERROR\] All latest release lookups failed' "${T}/out.log"
  same .github/docker-images.json && same README.md && same project/README.md
}

# if 조건 안에서는 set -e 가 꺼지므로 시험마다 별도 bash 로 실행
if [[ -n "${1:-}" ]]; then
  "$1"
  exit 0
fi
fail=0
for t in test_no_change test_bumps_one test_skips_failed_lookup test_fails_when_all_lookups_fail; do
  if bash "${BASH_SOURCE[0]}" "${t}"; then echo "PASS ${t}"; else echo "FAIL ${t}"; fail=1; fi
done
exit "${fail}"
