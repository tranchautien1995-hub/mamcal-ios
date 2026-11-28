# MầmCal 🌱

Ứng dụng iPhone bằng SwiftUI, dành cho **iOS 15.1 trở lên**, có IPA đóng gói để cài bằng TrollStore. Tiếng Việt, màu xanh lá, giao diện sáng/tối/theo hệ thống.

## Tính năng

- Lịch tháng bắt đầu từ thứ Hai. Bấm ngày để xem, thêm, sửa hoặc xóa bữa ăn. Tổng kcal hiện nhỏ ngay dưới số ngày.
- Calo **dưới mục tiêu: đỏ**, **bằng hoặc vượt: xanh**. Ngày chưa có món hiện “—”. Quy tắc màu này giữ nguyên cả khi bạn đặt mục tiêu giảm cân, đúng yêu cầu ban đầu.
- Mỗi ngày chia bữa sáng, trưa, tối, phụ; theo dõi kcal, tinh bột, **đạm/protein (cùng một chất)**, chất béo, chất xơ, đường và natri.
- Danh mục 38 thực phẩm phổ thông, tìm kiếm tiếng Việt không dấu, nhập số gram để tính khẩu phần; có thể tự nhập hoặc sửa mọi chỉ số.
- Chụp ảnh bằng camera hoặc chọn ảnh bằng trình chọn ảnh của iOS 15. Ước tính với OpenAI, kiểm tra/sửa rồi mới lưu.
- Mục tiêu theo tháng: kcal/ngày, các dưỡng chất, cân đầu tháng và thay đổi cân mong muốn (+ tăng, - giảm).
- Cân nặng từng ngày, sửa/xóa, biểu đồ 30 ngày và nhận xét tự động so sánh trung bình 7 ngày gần nhất với 7 ngày trước đó. Cần ít nhất 2 ngày cân ở mỗi khoảng; không coi ngày thiếu là 0 kg.
- Nhắc xem lại cân vào Chủ nhật 20:00 nếu cho phép thông báo. Nhận xét tính lại khi mở app hoặc ghi cân; không hứa chạy nền định kỳ khi iOS đình chỉ ứng dụng.
- Lưu cục bộ, xuất/khôi phục sao lưu JSON, giữ file gốc trước khi khôi phục và khóa ghi khi dữ liệu gốc không đọc được.

## Cài IPA trên iPhone

1. Mở tab **Actions → Build iOS IPA** trên GitHub.
2. Chọn lần chạy có dấu xanh. Nếu cần build lại, chọn **Run workflow** trên nhánh `main`.
3. Ở phần **Artifacts**, tải `MamCal-iOS15.1-TrollStore`. Giải nén ZIP để lấy `MamCal-iOS15.1-TrollStore.ipa`.
4. Chuyển IPA sang iPhone, chia sẻ file tới **TrollStore**, chọn **Install**.

Bạn cần có TrollStore hoạt động trên máy. IPA này dùng chữ ký ad-hoc, không cần chứng chỉ Apple Developer và không dùng để cài trực tiếp qua App Store. Không yêu cầu quyền root hoặc private entitlement. Tương thích iOS 15.1 là deployment target; kiểm tra thực tế trên thiết bị vẫn cần sau khi cài.

## Bắt đầu sử dụng

1. Vào **Mục tiêu**, chọn ngày thuộc tháng cần đặt, nhập cân đầu tháng, thay đổi mong muốn và kcal mỗi ngày. Mốc khởi tạo là +2 kg/tháng và 2.500 kcal/ngày để bạn chỉnh lại.
2. Vào **Nhật ký**, bấm một ngày → Thêm món. Chọn món trong danh mục hoặc tự nhập. Dinh dưỡng nhập tay là **tổng cho toàn bộ khẩu phần**, không phải /100 g. Với món danh mục, đổi gram sẽ tự tính lại từ /100 g.
3. Vào **Cân nặng** để ghi số cân thực tế. Nhận xét xuất hiện khi hai khoảng tuần đều có đủ số lần ghi.
4. Vào **Cài đặt → Giao diện** để chọn sáng/tối.

## Bật tính calo từ ảnh

Không cần triển khai máy chủ. Đây là app cá nhân dùng khóa của chính bạn:

1. Tạo API key tại [OpenAI](https://platform.openai.com/api-keys). Cần tài khoản API có hạn mức sử dụng; xem [giá dịch vụ](https://openai.com/api/pricing/).
2. Trong app: **Cài đặt → OpenAI API key → Lưu API key**. Model mặc định `gpt-4.1-mini`, có thể thay bằng model hỗ trợ ảnh và Structured Outputs.
3. Thêm món → **Từ ảnh** → chụp/chọn ảnh, mô tả khẩu phần nếu biết → **Ước tính từ ảnh**.
4. Kiểm tra kết quả → chỉnh món, gram, dưỡng chất và bữa → lưu.

Khóa được lưu bằng iOS Keychain, chỉ truy cập khi thiết bị mở khóa, không đồng bộ iCloud qua app, không xuất trong JSON và không nhúng vào mã nguồn. Không đưa API key vào GitHub Secrets để build app. Nếu phân phối app cho nhiều người, cần chuyển sang máy chủ xác thực riêng thay cho chia sẻ chung một khóa.

Ảnh chỉ được gửi khi chủ động bấm ước tính. App dựng lại ảnh JPEG tối đa 1.400 px để bỏ metadata và giảm dung lượng, gọi HTTPS tới `api.openai.com`, đặt `store: false`, không lưu ảnh trong nhật ký. Dữ liệu gửi được xử lý theo chính sách của dịch vụ API. App xử lý lỗi thiếu/sai khóa, hết hạn mức, không phải ảnh đồ ăn, phản hồi từ chối/chưa hoàn tất và hủy yêu cầu khi rời màn hình.

## Dinh dưỡng và mục tiêu

Số liệu thực phẩm phổ thông được làm tròn từ các loại thực phẩm tương ứng trong [USDA FoodData Central](https://fdc.nal.usda.gov/), không phải bảng được kiểm định cho từng công thức Việt Nam hay từng thương hiệu. “Chín/luộc” và “khô” được ghi trong tên món; khối lượng là phần ăn được. Sửa theo nhãn sản phẩm hoặc khẩu phần thực tế khi cần. Gia vị, dầu và nước sốt cần cộng vào bữa ăn.

Ước tính từ ảnh không đo chính xác khối lượng hoặc thành phần ẩn. Mục tiêu kg và kcal được nhập riêng; app không tự suy ra rằng +2 kg chắc chắn cần 2.500 kcal hay đảm bảo đạt số cân đó. Các mốc dinh dưỡng khởi tạo là giá trị tham khảo để chỉnh, không phải chỉ định cá nhân hóa.

## Build và kiểm thử

GitHub Actions chạy kiểm thử logic trên Linux, kiểm thử lưu/khôi phục dữ liệu trên iPhone Simulator, rồi build arm64 iPhone với deployment target 15.1 và đóng gói IPA. Dùng `macos-15` + Xcode 16.4 để hỗ trợ hệ điều hành cũ, không dùng `macos-latest` tự thay đổi.

Trên Mac có Xcode 16.4:

```sh
brew install xcodegen
swift test
bash scripts/test-ios.sh
bash scripts/build-ipa.sh
```

IPA nằm tại `build/MamCal-iOS15.1-TrollStore.ipa`. Không có thư viện iOS bên ngoài. `xcodegen generate` tạo project từ `project.yml`.

Những việc cần thử trên iPhone iOS 15.1: cho phép/từ chối camera, chọn ảnh, nhập món rồi đóng/mở app, lịch tháng 2 và qua năm, màu khi 2.499/2.500/2.501 kcal, chỉnh mục tiêu tháng khác, sửa/xóa cân, sáng/tối, xuất/khôi phục JSON, API lỗi và nhận diện một ảnh thật.

## Nguồn kỹ thuật

- [TrollStore chính thức](https://github.com/opa334/TrollStore)
- [XcodeGen Project Spec](https://github.com/yonaskolb/XcodeGen/blob/master/Docs/ProjectSpec.md)
- [GitHub macOS 15 runner](https://github.com/actions/runner-images/blob/main/images/macos/macos-15-arm64-Readme.md)
- [Apple Photos picker](https://developer.apple.com/documentation/photokit/selecting-photos-and-videos-in-ios)
- [OpenAI ảnh và thị giác](https://developers.openai.com/api/docs/guides/images-vision)
- [OpenAI Structured Outputs](https://developers.openai.com/api/docs/guides/structured-outputs)
