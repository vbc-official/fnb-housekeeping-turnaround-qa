import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
