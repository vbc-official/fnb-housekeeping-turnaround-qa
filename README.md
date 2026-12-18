# Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng

> **Nhóm chuyên môn:** F&B, Nhà hàng, Khách sạn & Du lịch | **Kho độc lập:** `vbc-official/fnb-housekeeping-turnaround-qa` | **Giấy phép:** MIT

Xây dựng quy trình thao tác chuẩn (SOP) dọn phòng khách sạn/homestay, định mức thời gian quay vòng phòng (Room Turnaround Time), quản lý đồ vải (Linen) và bảng chấm điểm kiểm tra chất lượng buồng (Room Inspection Checklist) không sót lỗi.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Chuẩn bị đào tạo đội ngũ nhân viên buồng phòng (Housekeeping) hoặc thuê ngoài dịch vụ dọn phòng cho chuỗi homestay/căn hộ dịch vụ.
- Khách hàng thường xuyên đánh giá thấp về vệ sinh (tóc rụng, mùi ẩm mốc, bụi gầm giường, ga trải giường ố) trên OTA.
- Tốc độ giao phòng sạch cho Lễ tân giờ cao điểm (14h00 check-in) quá chậm gây ùn ứ khách ở sảnh.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnb-housekeeping-turnaround-qa` để thực hiện: Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Chuẩn hóa quy trình dọn phòng (Housekeeping) và kiểm tra chất lượng buồng."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Tiêu chuẩn quốc gia TCVN 4391:2015 về Khách sạn - Xếp hạng (các yêu cầu về vệ sinh buồng ngủ, phòng tắm và trang thiết bị).
- Chuẩn mực vận hành bộ phận Buồng phòng (Housekeeping SOP) và quy trình kiểm soát hóa chất tẩy rửa an toàn (MSDS).
- Quy định quản lý tài sản, đồ vải (Par Stock Linen) và xử lý đồ thất lạc của khách (Lost & Found).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Số lượng & diện tích phòng** | Số lượng phòng theo từng hạng (Studio, 1PN, 2PN, Suite), diện tích trung bình và số giường mỗi phòng. |
| **Giờ Check-out & Check-in chuẩn** | Khung giờ trả phòng (thường 12h00) và nhận phòng (thường 14h00) để tính quỹ thời gian quay vòng cao điểm. |
| **Định mức đồ vải (Linen Par)** | Tỷ lệ bộ ga gối khăn dự phòng hiện có (chuẩn 3 Par: 1 trong phòng, 1 ở xưởng giặt, 1 trong kho) và quy trình giặt ủi. |
| **Danh mục hóa chất & dụng cụ** | Các loại dung dịch tẩy rửa kính, sàn, toilet, khử mùi, máy hút bụi và xe đẩy buồng phòng (Trolley). |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Số lượng & diện tích phòng": "<Số lượng phòng theo từng hạng (Studio, 1PN, 2PN,>",
  "Giờ Check-out & Check-in chuẩn": "<Khung giờ trả phòng (thường 12h00) và nhận phòng>",
  "Định mức đồ vải (Linen Par)": "<Tỷ lệ bộ ga gối khăn dự phòng hiện có (chuẩn 3 P>",
  "Danh mục hóa chất & dụng cụ": "<Các loại dung dịch tẩy rửa kính, sàn, toilet, kh>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Phân loại trạng thái phòng và thiết lập thứ tự ưu tiên dọn dẹp
  - Phối hợp với Lễ tân cập nhật trạng thái phòng theo thứ tự ưu tiên: 1. Phòng khách VIP/đặt sớm sắp nhận (VC/Priority) -> 2. Phòng khách đã trả (VD - Vacant Dirty) -> 3. Phòng khách đang ở yêu cầu dọn (OD - Occupied Dirty).
  - Quy định quy tắc gõ cửa 3 lần (Knock & Announce 'Housekeeping') trước khi mở cửa phòng dù hệ thống báo phòng trống.

### Bước 2: Thực hiện quy trình dọn phòng chuẩn 7 bước theo chiều kim đồng hồ
  - Bước 1-3: Mở cửa thông gió, tắt thiết bị điện không cần thiết, thu gom rác và lột toàn bộ ga gối khăn bẩn (kiểm tra kỹ đồ khách bỏ quên và vết bẩn đặc biệt trước khi cho vào túi giặt).
  - Bước 4-7: Trải giường phẳng theo chuẩn góc bệnh viện (Hospital Corner), lau bụi từ trên xuống dưới theo chiều kim đồng hồ, vệ sinh nhà tắm bằng bộ khăn riêng mã hóa màu (Color-coded Cloths), bổ sung amenities/minibar và hút bụi sàn từ trong ra cửa.

### Bước 3: Kiểm soát chất lượng phòng (Room Inspection) bởi Giám sát buồng
  - Giám sát viên kiểm tra ngẫu nhiên hoặc 100% phòng trước khi chuyển trạng thái sang 'Clean/Inspected' trên PMS bằng Checklist 25 điểm (đặc biệt soi kỹ tóc trên ga, mùi cống, dấu vân tay trên gương, hoạt động của điều hòa/nước nóng).
  - Áp dụng quy tắc 'Mắt khách hàng' (Guest-eye Check): ngồi lên giường và đứng ở cửa phòng tắm để nhìn các góc khuất mà khi đứng thẳng dễ bỏ sót.

### Bước 4: Quản lý đồ vải (Linen), Minibar và đồ thất lạc (Lost & Found)
  - Kiểm đếm đồ vải sạch - bẩn giao nhận với đơn vị giặt ủi hằng ngày, tách riêng khăn dính vết bẩn cứng đầu để tẩy điểm (Spot Cleaning) trước khi giặt.
  - Lập biên bản và lưu kho có niêm phong mọi tài sản khách bỏ quên (Lost & Found) ngay trong vòng 30 phút sau khi phát hiện, báo ngay cho Lễ tân liên hệ khách.

### Bước 5: Lập lịch bảo dưỡng sâu (Deep Cleaning) định kỳ theo tháng/quý
  - Lên lịch vệ sinh sâu định kỳ cho từng phòng: lật đệm (xoay đầu đệm mỗi quý), tẩy cặn vòi sen/vách kính, vệ sinh lưới lọc điều hòa, giặt rèm và ghế sofa.
  - Ghi nhận ngay các hư hỏng kỹ thuật (bóng đèn cháy, vòi nước rò rỉ, bản lề lỏng) vào phiếu yêu cầu sửa chữa (Maintenance Request) chuyển bộ phận Kỹ thuật.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Định mức thời gian dọn phòng chuẩn: Phòng khách đang ở (Stay-over) 15-20 phút; Phòng khách trả (Check-out) 25-35 phút (phòng tiêu chuẩn) và 45-60 phút (Suite/Villa).
- Năng suất chuẩn nhân viên buồng: 12-16 phòng/ca 8 giờ đối với khách sạn tiêu chuẩn (tùy tỷ lệ phòng Check-out vs Stay-over).
- Quy tắc mã hóa màu khăn lau (Color Coding) bắt buộc: Đỏ (bồn cầu/sàn toilet), Vàng (bồn rửa mặt/vách kính tắm), Xanh dương (bề mặt gỗ/kính phòng ngủ) để tuyệt đối chống lây nhiễm chéo.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Dùng chung một chiếc khăn để lau bồn cầu rồi lau bồn rửa mặt hoặc cốc uống nước, gây mất vệ sinh nghiêm trọng và bị khách quay clip tố cáo.
- [!] Nhân viên buồng tự ý bỏ qua công đoạn kiểm tra minibar hoặc báo phòng sạch khi chưa kiểm tra nước nóng/wifi, dẫn đến khách vừa check-in đã phải đổi phòng.
- [!] Không có bộ đồ vải dự phòng đủ 3 Par khiến giờ cao điểm phải chờ xưởng giặt trả đồ mới dọn được phòng.

### Checklist đầu ra bắt buộc
- [ ] Tài liệu SOP Quy trình dọn phòng 7 bước kèm sơ đồ di chuyển theo chiều kim đồng hồ.
- [ ] Bảng chấm điểm kiểm tra chất lượng phòng (Room Inspection Checklist 25 điểm) dành cho Giám sát.
- [ ] Quy định mã hóa màu khăn lau, an toàn hóa chất và quy trình xử lý đồ thất lạc Lost & Found.
- [ ] Kế hoạch định biên nhân sự buồng phòng theo công suất và lịch Deep Cleaning hằng quý.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnb-housekeeping-turnaround-qa.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnb-housekeeping-turnaround-qa` (Windows) hoặc `~/.gemini/config/plugins/fnb-housekeeping-turnaround-qa` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnb-housekeeping-turnaround-qa/` vào `.agents/skills/fnb-housekeeping-turnaround-qa` hoặc `.claude/skills/fnb-housekeeping-turnaround-qa`.

### Cấu trúc tệp trong Repository
```text
fnb-housekeeping-turnaround-qa/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnb-housekeeping-turnaround-qa/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
