#!/usr/bin/env python3
"""Python runner and input validator for fnb-housekeeping-turnaround-qa."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "314",
  "slug": "fnb-housekeeping-turnaround-qa",
  "title": "Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng",
  "description": "Xây dựng quy trình thao tác chuẩn (SOP) dọn phòng khách sạn/homestay, định mức thời gian quay vòng phòng (Room Turnaround Time), quản lý đồ vải (Linen) và bảng chấm điểm kiểm tra chất lượng buồng (Room Inspection Checklist) không sót lỗi.",
  "category": "F&B, Nhà hàng, Khách sạn & Du lịch",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Số lượng & diện tích phòng",
      "detail": "Số lượng phòng theo từng hạng (Studio, 1PN, 2PN, Suite), diện tích trung bình và số giường mỗi phòng."
    },
    {
      "field": "Giờ Check-out & Check-in chuẩn",
      "detail": "Khung giờ trả phòng (thường 12h00) và nhận phòng (thường 14h00) để tính quỹ thời gian quay vòng cao điểm."
    },
    {
      "field": "Định mức đồ vải (Linen Par)",
      "detail": "Tỷ lệ bộ ga gối khăn dự phòng hiện có (chuẩn 3 Par: 1 trong phòng, 1 ở xưởng giặt, 1 trong kho) và quy trình giặt ủi."
    },
    {
      "field": "Danh mục hóa chất & dụng cụ",
      "detail": "Các loại dung dịch tẩy rửa kính, sàn, toilet, khử mùi, máy hút bụi và xe đẩy buồng phòng (Trolley)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Phân loại trạng thái phòng và thiết lập thứ tự ưu tiên dọn dẹp",
      "actions": [
        "Phối hợp với Lễ tân cập nhật trạng thái phòng theo thứ tự ưu tiên: 1. Phòng khách VIP/đặt sớm sắp nhận (VC/Priority) -> 2. Phòng khách đã trả (VD - Vacant Dirty) -> 3. Phòng khách đang ở yêu cầu dọn (OD - Occupied Dirty).",
        "Quy định quy tắc gõ cửa 3 lần (Knock & Announce 'Housekeeping') trước khi mở cửa phòng dù hệ thống báo phòng trống."
      ]
    },
    {
      "stepTitle": "Thực hiện quy trình dọn phòng chuẩn 7 bước theo chiều kim đồng hồ",
      "actions": [
        "Bước 1-3: Mở cửa thông gió, tắt thiết bị điện không cần thiết, thu gom rác và lột toàn bộ ga gối khăn bẩn (kiểm tra kỹ đồ khách bỏ quên và vết bẩn đặc biệt trước khi cho vào túi giặt).",
        "Bước 4-7: Trải giường phẳng theo chuẩn góc bệnh viện (Hospital Corner), lau bụi từ trên xuống dưới theo chiều kim đồng hồ, vệ sinh nhà tắm bằng bộ khăn riêng mã hóa màu (Color-coded Cloths), bổ sung amenities/minibar và hút bụi sàn từ trong ra cửa."
      ]
    },
    {
      "stepTitle": "Kiểm soát chất lượng phòng (Room Inspection) bởi Giám sát buồng",
      "actions": [
        "Giám sát viên kiểm tra ngẫu nhiên hoặc 100% phòng trước khi chuyển trạng thái sang 'Clean/Inspected' trên PMS bằng Checklist 25 điểm (đặc biệt soi kỹ tóc trên ga, mùi cống, dấu vân tay trên gương, hoạt động của điều hòa/nước nóng).",
        "Áp dụng quy tắc 'Mắt khách hàng' (Guest-eye Check): ngồi lên giường và đứng ở cửa phòng tắm để nhìn các góc khuất mà khi đứng thẳng dễ bỏ sót."
      ]
    },
    {
      "stepTitle": "Quản lý đồ vải (Linen), Minibar và đồ thất lạc (Lost & Found)",
      "actions": [
        "Kiểm đếm đồ vải sạch - bẩn giao nhận với đơn vị giặt ủi hằng ngày, tách riêng khăn dính vết bẩn cứng đầu để tẩy điểm (Spot Cleaning) trước khi giặt.",
        "Lập biên bản và lưu kho có niêm phong mọi tài sản khách bỏ quên (Lost & Found) ngay trong vòng 30 phút sau khi phát hiện, báo ngay cho Lễ tân liên hệ khách."
      ]
    },
    {
      "stepTitle": "Lập lịch bảo dưỡng sâu (Deep Cleaning) định kỳ theo tháng/quý",
      "actions": [
        "Lên lịch vệ sinh sâu định kỳ cho từng phòng: lật đệm (xoay đầu đệm mỗi quý), tẩy cặn vòi sen/vách kính, vệ sinh lưới lọc điều hòa, giặt rèm và ghế sofa.",
        "Ghi nhận ngay các hư hỏng kỹ thuật (bóng đèn cháy, vòi nước rò rỉ, bản lề lỏng) vào phiếu yêu cầu sửa chữa (Maintenance Request) chuyển bộ phận Kỹ thuật."
      ]
    }
  ],
  "rules": [
    "Định mức thời gian dọn phòng chuẩn: Phòng khách đang ở (Stay-over) 15-20 phút; Phòng khách trả (Check-out) 25-35 phút (phòng tiêu chuẩn) và 45-60 phút (Suite/Villa).",
    "Năng suất chuẩn nhân viên buồng: 12-16 phòng/ca 8 giờ đối với khách sạn tiêu chuẩn (tùy tỷ lệ phòng Check-out vs Stay-over).",
    "Quy tắc mã hóa màu khăn lau (Color Coding) bắt buộc: Đỏ (bồn cầu/sàn toilet), Vàng (bồn rửa mặt/vách kính tắm), Xanh dương (bề mặt gỗ/kính phòng ngủ) để tuyệt đối chống lây nhiễm chéo."
  ],
  "pitfalls": [
    "Dùng chung một chiếc khăn để lau bồn cầu rồi lau bồn rửa mặt hoặc cốc uống nước, gây mất vệ sinh nghiêm trọng và bị khách quay clip tố cáo.",
    "Nhân viên buồng tự ý bỏ qua công đoạn kiểm tra minibar hoặc báo phòng sạch khi chưa kiểm tra nước nóng/wifi, dẫn đến khách vừa check-in đã phải đổi phòng.",
    "Không có bộ đồ vải dự phòng đủ 3 Par khiến giờ cao điểm phải chờ xưởng giặt trả đồ mới dọn được phòng."
  ],
  "checklist": [
    "Tài liệu SOP Quy trình dọn phòng 7 bước kèm sơ đồ di chuyển theo chiều kim đồng hồ.",
    "Bảng chấm điểm kiểm tra chất lượng phòng (Room Inspection Checklist 25 điểm) dành cho Giám sát.",
    "Quy định mã hóa màu khăn lau, an toàn hóa chất và quy trình xử lý đồ thất lạc Lost & Found.",
    "Kế hoạch định biên nhân sự buồng phòng theo công suất và lịch Deep Cleaning hằng quý."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
