#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="314"
SKILL_SLUG="fnb-housekeeping-turnaround-qa"
REPO_URL="https://github.com/vbc-official/fnb-housekeeping-turnaround-qa.git"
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
  printf '  - %s: %s\n' "Số lượng & diện tích phòng" "Số lượng phòng theo từng hạng (Studio, 1PN, 2PN, Suite), diện tích trung bình và số giường mỗi phòng."
  printf '  - %s: %s\n' "Giờ Check-out & Check-in chuẩn" "Khung giờ trả phòng (thường 12h00) và nhận phòng (thường 14h00) để tính quỹ thời gian quay vòng cao điểm."
  printf '  - %s: %s\n' "Định mức đồ vải (Linen Par)" "Tỷ lệ bộ ga gối khăn dự phòng hiện có (chuẩn 3 Par: 1 trong phòng, 1 ở xưởng giặt, 1 trong kho) và quy trình giặt ủi."
  printf '  - %s: %s\n' "Danh mục hóa chất & dụng cụ" "Các loại dung dịch tẩy rửa kính, sàn, toilet, khử mùi, máy hút bụi và xe đẩy buồng phòng (Trolley)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Tài liệu SOP Quy trình dọn phòng 7 bước kèm sơ đồ di chuyển theo chiều kim đồng hồ."
  printf '%s\n' "2. [ ] Bảng chấm điểm kiểm tra chất lượng phòng (Room Inspection Checklist 25 điểm) dành cho Giám sát."
  printf '%s\n' "3. [ ] Quy định mã hóa màu khăn lau, an toàn hóa chất và quy trình xử lý đồ thất lạc Lost & Found."
  printf '%s\n' "4. [ ] Kế hoạch định biên nhân sự buồng phòng theo công suất và lịch Deep Cleaning hằng quý."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Phân loại trạng thái phòng và thiết lập thứ tự ưu tiên dọn dẹp"
  printf '   - %s\n' "Phối hợp với Lễ tân cập nhật trạng thái phòng theo thứ tự ưu tiên: 1. Phòng khách VIP/đặt sớm sắp nhận (VC/Priority) -> 2. Phòng khách đã trả (VD - Vacant Dirty) -> 3. Phòng khách đang ở yêu cầu dọn (OD - Occupied Dirty)."
  printf '   - %s\n' "Quy định quy tắc gõ cửa 3 lần (Knock & Announce 'Housekeeping') trước khi mở cửa phòng dù hệ thống báo phòng trống."
  printf '%s\n' "2. Thực hiện quy trình dọn phòng chuẩn 7 bước theo chiều kim đồng hồ"
  printf '   - %s\n' "Bước 1-3: Mở cửa thông gió, tắt thiết bị điện không cần thiết, thu gom rác và lột toàn bộ ga gối khăn bẩn (kiểm tra kỹ đồ khách bỏ quên và vết bẩn đặc biệt trước khi cho vào túi giặt)."
  printf '   - %s\n' "Bước 4-7: Trải giường phẳng theo chuẩn góc bệnh viện (Hospital Corner), lau bụi từ trên xuống dưới theo chiều kim đồng hồ, vệ sinh nhà tắm bằng bộ khăn riêng mã hóa màu (Color-coded Cloths), bổ sung amenities/minibar và hút bụi sàn từ trong ra cửa."
  printf '%s\n' "3. Kiểm soát chất lượng phòng (Room Inspection) bởi Giám sát buồng"
  printf '   - %s\n' "Giám sát viên kiểm tra ngẫu nhiên hoặc 100% phòng trước khi chuyển trạng thái sang 'Clean/Inspected' trên PMS bằng Checklist 25 điểm (đặc biệt soi kỹ tóc trên ga, mùi cống, dấu vân tay trên gương, hoạt động của điều hòa/nước nóng)."
  printf '   - %s\n' "Áp dụng quy tắc 'Mắt khách hàng' (Guest-eye Check): ngồi lên giường và đứng ở cửa phòng tắm để nhìn các góc khuất mà khi đứng thẳng dễ bỏ sót."
  printf '%s\n' "4. Quản lý đồ vải (Linen), Minibar và đồ thất lạc (Lost & Found)"
  printf '   - %s\n' "Kiểm đếm đồ vải sạch - bẩn giao nhận với đơn vị giặt ủi hằng ngày, tách riêng khăn dính vết bẩn cứng đầu để tẩy điểm (Spot Cleaning) trước khi giặt."
  printf '   - %s\n' "Lập biên bản và lưu kho có niêm phong mọi tài sản khách bỏ quên (Lost & Found) ngay trong vòng 30 phút sau khi phát hiện, báo ngay cho Lễ tân liên hệ khách."
  printf '%s\n' "5. Lập lịch bảo dưỡng sâu (Deep Cleaning) định kỳ theo tháng/quý"
  printf '   - %s\n' "Lên lịch vệ sinh sâu định kỳ cho từng phòng: lật đệm (xoay đầu đệm mỗi quý), tẩy cặn vòi sen/vách kính, vệ sinh lưới lọc điều hòa, giặt rèm và ghế sofa."
  printf '   - %s\n' "Ghi nhận ngay các hư hỏng kỹ thuật (bóng đèn cháy, vòi nước rò rỉ, bản lề lỏng) vào phiếu yêu cầu sửa chữa (Maintenance Request) chuyển bộ phận Kỹ thuật."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Định mức thời gian dọn phòng chuẩn: Phòng khách đang ở (Stay-over) 15-20 phút; Phòng khách trả (Check-out) 25-35 phút (phòng tiêu chuẩn) và 45-60 phút (Suite/Villa)."
  printf '  * %s\n' "Năng suất chuẩn nhân viên buồng: 12-16 phòng/ca 8 giờ đối với khách sạn tiêu chuẩn (tùy tỷ lệ phòng Check-out vs Stay-over)."
  printf '  * %s\n' "Quy tắc mã hóa màu khăn lau (Color Coding) bắt buộc: Đỏ (bồn cầu/sàn toilet), Vàng (bồn rửa mặt/vách kính tắm), Xanh dương (bề mặt gỗ/kính phòng ngủ) để tuyệt đối chống lây nhiễm chéo."
    ;;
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
