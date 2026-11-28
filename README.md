# MầmCal 🌱

Ứng dụng iPhone bằng SwiftUI, dành cho **iOS 15.1 trở lên**, có IPA đóng gói để cài bằng TrollStore. Tiếng Việt, màu xanh lá, giao diện sáng/tối/theo hệ thống.

## Tính năng

- Lịch tháng bắt đầu từ thứ Hai. Bấm ngày để xem, thêm, sửa hoặc xóa bữa ăn. Tổng kcal hiện nhỏ ngay dưới số ngày.
- Calo **dưới mục tiêu: đỏ**, **bằng hoặc vượt: xanh**. Ngày chưa có món hiện “—”. Quy tắc màu này giữ nguyên cả khi bạn đặt mục tiêu giảm cân, đúng yêu cầu ban đầu.
- Mỗi ngày chia bữa sáng, trưa, tối, phụ; theo dõi kcal, tinh bột, **đạm/protein (cùng một chất)**, chất béo, chất xơ, đường và natri.
- Menu 72 món ăn hoàn chỉnh, chia 5 nhóm: phở/bún/món nước, cơm/món đĩa, bánh mì/xôi, cháo/món nhẹ, ăn vặt/đồ uống. Mỗi món có cỡ nhỏ/vừa/lớn, tổng cộng 216 lựa chọn khẩu phần.
- Có bún bò Huế, bún bò giò heo/đặc biệt, phở tái bò, phở nạm bò, phở tái nạm, cơm tấm, cơm gà, hủ tiếu, mì Quảng và nhiều món khác. Tìm không dấu, hỗ trợ tìm theo cỡ như `pho tai lon`.
- Chọn cỡ rồi nhập số tô/đĩa/ổ/phần/ly, ví dụ 1 tô lớn hoặc 0,5 đĩa vừa. Calo và mọi dưỡng chất tự tính theo cả món, có thể sửa trước khi lưu. Nhật ký hiện số lượng và cỡ đã chọn.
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
2. Vào **Nhật ký**, bấm một ngày → Thêm món → **Menu món ăn**. Tìm món hoặc chọn nhóm, bấm cỡ nhỏ/vừa/lớn rồi nhập số lượng. Ví dụ: **Phở nạm bò → Tô lớn → 1 tô**. Có thể nhập `0,5` để ghi nửa phần. Đổi cỡ hoặc số lượng sẽ tính lại toàn bộ dưỡng chất; sau đó có thể chỉnh số liệu cho đúng món thực tế. Với **Thêm món khác**, dinh dưỡng nhập tay là **tổng của khẩu phần đã ăn**.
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

Menu dùng **ước tính theo công thức và khẩu phần mẫu trong app**, không phải số đo dinh dưỡng của một quán cụ thể. Mỗi mô tả ghi rõ các thành phần đã tính, gồm món chính và đồ ăn kèm/nước chấm được liệt kê. Năng lượng phở bò cỡ vừa có thể đối chiếu mốc khoảng 430 kcal trong [tài liệu tham khảo về dinh dưỡng tại Việt Nam](https://soms.or.kr/archive/3.DR%20DO%20DIEP-%20OB%20VIETNAM%2025.10.2024.pdf); điều đó không xác nhận toàn bộ 72 công thức trong app.

Cỡ vừa là khẩu phần gốc của từng món; cỡ nhỏ bằng 80%, cỡ lớn bằng 125% cả khối lượng và dưỡng chất của cỡ vừa. Đây là quy ước mẫu để chọn nhanh, không phải chuẩn cỡ tô chung cho các quán. Khối lượng gồm cả nước dùng với món nước. Có thể chỉnh calo và dưỡng chất theo món của quán; các món thêm ngoài mô tả cần ghi riêng. Giá trị tham khảo có thể sai khác theo lượng dầu, nước dùng, thịt và topping.

Phiên bản 1.1 giữ nguyên mã ứng dụng để cài đè qua TrollStore. Dữ liệu cũ vẫn đọc được; các món ghi trước đây được giữ nguyên số liệu và đơn vị gram. Món menu mới lưu thêm cỡ và số lượng, không tự đổi số liệu của bữa ăn cũ khi danh mục cập nhật.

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
