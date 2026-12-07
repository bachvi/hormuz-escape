# Hormuz Escape — Thiết kế game (bản lưu tham chiếu)

Ngày lưu: 2026-12-07
Trạng thái: Prototype đã xong, giữ nguyên — chỉ bàn thiết kế, chưa sửa prototype theo hệ daily thật.

## 1. Ý tưởng cốt lõi

- Tên tạm: **Hormuz Escape**
- Thể loại: Arcade sinh tồn né tránh, top-down 2D, mobile-first, chơi trên trình duyệt.
- Pitch 1 câu: Bạn là thuyền trưởng đội tàu buôn trung lập, đưa hàng qua eo biển đang báo động, chỉ né và sống sót — không bắn trả, không tiêu diệt ai.
- Mỗi lượt chơi: 60–90 giây, qua 7 chặng, tổng 4.200 m.

## 2. Quy tắc trung lập — tránh chính trị

- Không cờ, không tên nước, không tên thủ đô, không ngôn ngữ thật, không tin tức / ngày tháng / sự kiện thật.
- Không gọi ai là “quân địch / quân ta”. Chỉ gọi: mối nguy, tàu lạ không cờ, lực lượng không xác định, hệ thống phòng thủ tự động.
- Các vùng dùng tên giả: Vùng Xám, Hành Lang Hẹp, Cửa Bão.
- Người chơi chỉ phòng thủ và né tránh, không tấn công.

## 3. Cách chơi

- Góc nhìn từ trên xuống, tàu đi từ dưới lên trên.
- 1 ngón tay: vuốt trái / phải để lái. Tàu lớn có quán tính, không quay gắt được, phải đoán trước.
- Chạm giữ để tăng tốc, thả ra để giảm tốc. Tăng tốc vượt nhanh vùng nguy hiểm nhưng khó né mìn hơn.
- Trên máy tính: ← / → lái, Shift tăng tốc, Space thả khói.
- Thân tàu có 3 điểm hư hại (tàu dầu: 5). Chạm mìn / tên lửa / xuồng là mất 1 điểm. Hết là chìm.
- Màn hình thua hiện % đã đi + số mét còn thiếu, nút Chơi lại ngay.

## 4. 5 loại nguy hiểm — mỗi loại né một kiểu

1. **Thủy lôi trôi:** đứng yên hoặc trôi chậm theo dòng nước, vòng đỏ nhấp nháy. Né bằng lái sớm.
2. **Tên lửa:** không bắn bất ngờ. Vùng đỏ hình quạt + tiếng còi + đếm 1,5–2 giây trước. Phải rời khỏi vùng đó.
3. **Xuồng không người lái:** chạy nhanh, đuổi theo 3–4 giây rồi tự nổ. Né bằng bẻ lái gấp hoặc thả khói cắt đuôi.
4. **Tàu tuần tra:** đi ngang, quét đèn pha. Ở trong đèn quá 2 giây sẽ bị khóa mục tiêu. Phải đi sau lưng nó hoặc nấp sau đảo / tàu hàng.
5. **Phi cơ:** chỉ thấy bóng trên mặt nước trước, 1 giây sau bom rơi vào chỗ đó. Nhìn bóng để đoán.

Nguyên tắc công bằng: mọi nguy hiểm đều báo trước. Chết vì không kịp phản ứng thì người chơi thấy lỗi do mình, sẽ chơi lại ngay. Chết bất ngờ không báo trước thì họ xóa game.

## 5. 7 chặng

1. Cửa ngõ — chỉ có mìn trôi
2. Hành lang hẹp — thêm xuồng tự hành đuổi theo
3. Vùng sương mù — tầm nhìn hẹp, dựa vào radar
4. Vùng quét đèn pha — tàu tuần tra khóa mục tiêu
5. Vùng tên lửa — cảnh báo trước 2 giây
6. Bão đêm — sóng lớn làm tàu trôi dạt
7. Lối thoát — tất cả dồn lại cùng lúc, nhưng ngắn

## 6. Cái gây nghiện

- **Near-miss:** lách qua mìn trong gang tấc được + điểm, màn hình rung nhẹ, chữ “SUÝT NỮA!”. Lách liên tiếp 3 lần được combo x2, x3.
- **Cứu hộ:** phao cứu sinh, thuyền viên trôi dạt dọc đường. Rẽ qua cứu được + tiền và + 1 đoạn truyện ngắn.
- **Hàng hóa:** nhặt container trôi để đổi tiền nâng cấp. Container thường nằm ngay cạnh mìn — tham hay an toàn, người chơi tự chọn.

## 7. Đội tàu và nâng cấp (meta giữ chân)

- Tàu cá nhỏ: nhanh, ít máu, dễ lách
- Tàu container: cân bằng
- Tàu chở dầu lớn: chậm, nhiều máu, chở được nhiều hàng hơn, kiếm tiền nhanh hơn (prototype: 5♥, tiền ×2)
- Tàu LNG: mở sau, có khiên chống 1 lần
- Nâng cấp bằng tiền trong game: động cơ (tăng tốc nhanh hơn), thân tàu (+1 máu), radar (thấy mìn từ xa hơn), khói (thêm 1 lần dùng).

## 8. Hệ giữ chân — kết luận nghiên cứu 2026-12-07

**Kết luận: nhiệm vụ ngày thật làm chính, nhiệm vụ phiên chỉ làm lớp phụ. Không làm session-only.**

Lý do (có nguồn trong file nghiên cứu):
- Nhiệm vụ phiên xong trong 3–5 lượt, 5–10 phút là hết, ngày mai không có lý do mở lại.
- Nhiệm vụ ngày tạo thói quen quay lại, chuỗi ngày, nhiệm vụ mới lúc 00:00.
- Baseline hyper-casual rất thấp (GameAnalytics 2026, 16.262 game): D1 ~22%, D7 dưới 4%, D30 0,68–0,79%. Top 25%: D1 >30%, D7 6–7%, D30 1,6–1,8%.
- Nhiệm vụ ngày không phải phép màu: DAU +5–10%, giữ chân +1–2 điểm phần trăm (IndieHackers). Nhỏ nhưng cộng dồn vào nhóm sống lâu nhất.
- Doanh thu quảng cáo: session thắng ngày đầu, daily thắng trọn đời. Mô hình cho game này (ARPDAU quảng cáo 0,034 USD): LTV quảng cáo / lượt cài ~0,105 USD (session-only) vs ~0,126 USD (daily), +20%. Ở 3.000 cài/ngày: ~316 USD/ngày vs ~377 USD/ngày (+61 USD/ngày).
- Google Play vs App Store: cơ chế nào tốt hơn thì giống nhau ở cả hai; chỉ khác mức tiền — iOS kiếm nhiều hơn Android ~30% mỗi DAU.
- **Cảnh báo:** không có A/B test công khai nào so sánh trực tiếp daily vs session từ Unity / AppLovin / ironSource / AdMob / GameAnalytics. Kết luận là suy ra từ cơ chế + benchmark + consensus live-ops, không phải hiệu quả đo trực tiếp.

### Stack giữ chân được khuyên (không làm lẻ 1 cái)

1. **Nhiệm vụ ngày — chính:** 3/ngày, bốc từ kho ~12 nhiệm vụ, không lặp đúng 3 cái 2 ngày liên tiếp. Làm xong trong 5–10 phút / 3–6 lượt. Reset 00:00 giờ địa phương, kiểu rollover khi mở game, hiện đếm ngược tới nửa đêm. Phần thưởng xu + XP, luôn miễn phí khi nhận. Làm hết 3 được rương bonus.
   - Ví dụ: sống sót 60 giây / né 25 mìn (dễ); sống sót 90 giây / 1.500 điểm 1 chuyến / near-miss 5 xuồng (vừa); né 15 tên lửa trong ngày / sống sót 75 giây không khiên (khó).
   - Kho 12 không phải làm 1 lần là hết — mỗi ngày bốc lại 3 cái khác nhau, độ khó tăng theo cấp tàu.
2. **Mục tiêu phiên / lượt chạy — phụ:** không giới hạn, theo từng lượt: kỷ lục điểm, sống sót lâu nhất, near-miss, 3 mục tiêu xoay theo lượt trả xu nhỏ. Đây là lớp binge, không thay hệ daily.
3. **Nhiệm vụ tuần + bảng xếp hạng:** 1 nhiệm vụ tuần (ví dụ né 400 mối nguy / tuần), reset thứ 2 00:00 giờ địa phương. Bảng tuần reset cùng lúc. Đây là cầu D7 → D30.
4. **Chuỗi đăng nhập 7 ngày (đã làm mềm):** ngày 1–6 xu tăng dần, ngày 7 thưởng lớn (skin tàu hiếm / vệt khói). Lỡ 1 ngày: chuỗi −1, không reset về 0; 1 lần đóng băng miễn phí / tuần; khôi phục chuỗi 1 lần / tuần bằng quảng cáo thưởng.
5. **Mùa / battle-pass-lite:** thêm khi D1 ≥30% và D7 ≥8%. Mùa 4 tuần, 20–30 bậc, track miễn phí trước. XP chỉ từ nhiệm vụ ngày + tuần. Thưởng là đồ trang trí (tàu, vệt khói, vụ nổ), không ảnh hưởng công bằng né tránh.
6. **Sưu tầm và phá kỷ lục cá nhân:** 7 tem cảng, tàu mới cần tích tiền nhiều ngày, kỷ lục quãng đường / combo near-miss cao nhất.

### Câu hỏi đã trả lời 2026-12-07: làm hết kho thì sao?

- Kho không phải nội dung 1 lần. Mỗi ngày bốc lại, độ khó tăng dần.
- Thứ giữ người chơi không phải “còn nhiệm vụ chưa làm”, mà là: nhiệm vụ ngày xoay vòng + nhiệm vụ tuần + bảng tuần + chuỗi ngày + mùa giải + sưu tầm + phá kỷ lục của chính mình.
- Nhiệm vụ ngày chỉ là cái cớ để mở game mỗi ngày. Thứ giữ lâu là chuỗi, bảng, mùa, và cảm giác giỏi lên từng ngày.

## 9. Quảng cáo — quy tắc

- **Rewarded (tự nguyện, không bắt buộc):** nhân đôi phần thưởng nhiệm vụ khi nhận (tối đa 3 lần/ngày), hồi sinh 1 lần mỗi lượt, nhân đôi xu khi thua. Không bao giờ khóa phần thưởng gốc sau quảng cáo. eCPM cao nhất, hoàn thành 80–90%.
- **Interstitial:** chỉ ở màn hình thua, tối đa 1 lần / 90 giây, tối đa 1 lần / 2 lượt thua, tối đa 3 lần / phiên. Không có trong phiên đầu, không ở lần thua đầu, không trong 60 giây đầu.
- **Banner:** chỉ ở menu, không bao giờ trong lúc chơi.
- Mediation: AdMob + AppLovin MAX hoặc Unity LevelPlay bidding, không dùng 1 SDK duy nhất.
- Đo từ ngày 1: D1/D7/D30, sessions/day, impressions/DAU, ARPDAU, ad LTV D7/D30. A/B test daily vs hybrid trên 10–20% người chơi.

## 10. Hình ảnh và âm thanh

- 2D top-down, phẳng, biển xanh đậm, tàu và mìn tương phản rõ. Không cần đồ họa thực tế, càng rõ càng dễ chơi trên điện thoại nhỏ.
- Âm thanh: tiếng sóng, tiếng còi báo động khi có tên lửa, nhạc nền căng dần khi vào chặng cuối. Rung nhẹ khi near-miss.

## 11. Asset — full pack 12 asset (2026-12-07)

Thư mục: `~/workspace/hormuz-escape/assets/`

1. Tàu chở hàng chính
2. Thủy lôi
3. Xuồng không người lái
4. Nền biển
5. Tàu tuần tra
6. Phi cơ
7. Đội tàu: tàu cá, tàu dầu, tàu LNG (1 ảnh sheet)
8. Đồ nhặt / power-up: container, phao, khiên radar, khói (1 ảnh sheet)
9. UI icons: nút chơi, máu, tiền, combo
10. Đảo + cảng + hải đăng
11. Tên lửa + vùng cảnh báo đỏ
12. Hiệu ứng: nổ, vệt khói, sóng bắn nước

Lưu ý: các ảnh gốc có nền biển liền, chưa tách nền trong suốt hoàn toàn. Khi đưa vào Unity / Godot / HTML5 cần cắt nền hoặc xuất lại bản transparent riêng cho từng sprite. Sprite trong prototype được vẽ lại bằng canvas theo đúng phong cách phẳng để chuyển động mượt.

## 12. Prototype hiện tại — giữ nguyên

- Artifact slug: `hormuz-escape` (web, mobile-first, chơi trên trình duyệt, không cần cài app)
- Đã lái thử: bấm “RA KHƠI” → game chạy, điểm và quãng đường tăng, banner “CHẶNG 1: CỬA NGÕ” hiện, nút Thả khói trừ lượt 1→0 và tự khóa, nút Tạm dừng / Đi tiếp hoạt động, chọn thẻ tàu chở dầu hoạt động.
- **Điểm chưa đúng với thiết kế ở trên (đã kiểm tra 2026-12-07):** panel trong prototype ghi “Nhiệm vụ hôm nay” nhưng code thực chất chỉ là nhiệm vụ theo phiên chơi — không lưu qua ngày, không có localStorage / ngày giờ, tải lại trang là tính lại từ đầu. Sau khi xong 3 nhiệm vụ vẫn chơi lại ngay, không bị khóa. Đây là chỗ cần sửa nếu làm hệ daily thật, chưa sửa theo yêu cầu của người chơi ngày 2026-12-07.
- Âm thanh synth WebAudio và rung near-miss chưa kiểm chứng được bằng tai / tay thật trong audit.
- Font Be Vietnam Pro bị chặn trong audit, trang hiển thị bằng font dự phòng.

## 13. Tài liệu liên quan

- Nghiên cứu daily vs session: `~/workspace/research_notes/hormuz-daily-vs-session-missions-20261207-0430/report.md`
- Trang tổng hợp nghiên cứu: artifact slug `daily-vs-session-missions`
- Prototype: artifact slug `hormuz-escape`
- Asset: `~/workspace/hormuz-escape/assets/`

## 14. Việc còn chờ quyết định

- [ ] Sửa prototype theo hệ daily thật (localStorage theo ngày địa phương, reset 00:00, rollover khi mở game) hay chỉ đổi tên thành “Nhiệm vụ phiên chơi”?
- [ ] Thêm nhiệm vụ tuần + bảng tuần + chuỗi 7 ngày vào prototype?
- [ ] Xuất lại asset bản transparent riêng cho từng sprite?
