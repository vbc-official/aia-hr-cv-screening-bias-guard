#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="470"
SKILL_SLUG="aia-hr-cv-screening-bias-guard"
REPO_URL="https://github.com/vbc-official/aia-hr-cv-screening-bias-guard.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Bảng mô tả công việc (JD) chuẩn hóa" "Tách rõ Yêu cầu bắt buộc (Must-have) và Điểm cộng (Nice-to-have) kèm số năm kinh nghiệm/kỹ năng cụ thể."
  printf '  - %s: %s\n' "Thang điểm đánh giá (Scoring Rubric)" "Trọng số từng tiêu chí (ví dụ: Kỹ năng chuyên môn 50%, Kinh nghiệm ngành 30%, Ngoại ngữ/Bằng cấp 20%)."
  printf '  - %s: %s\n' "Hồ sơ ứng viên (CV PDF/DOCX)" "Tập CV đầu vào từ hệ thống ATS hoặc email tuyển dụng."
  printf '  - %s: %s\n' "Quy trình phê duyệt của HR" "Cách HR xem bảng tổng hợp và kiểm tra lại các hồ sơ bị xếp hạng thấp."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Script trích xuất CV và che giấu thông tin nhân khẩu học (Blind Screening Preprocessor)."
  printf '%s\n' "2. [ ] Bảng Rubric chấm điểm theo trọng số đã thống nhất với Hiring Manager."
  printf '%s\n' "3. [ ] Prompt chấm điểm xuất JSON có `evidence_quote` và chống Prompt Injection."
  printf '%s\n' "4. [ ] Bảng tổng hợp ứng viên cho HR duyệt (kèm điểm cần làm rõ khi phỏng vấn)."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
