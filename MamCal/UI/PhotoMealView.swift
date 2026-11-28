import SwiftUI
import AVFoundation

struct PhotoMealView: View {
    let date: Date
    @AppStorage("aiModel") private var model = "gpt-4.1-mini"
    @State private var image: UIImage?
    @State private var showLibrary = false
    @State private var showCamera = false
    @State private var note = ""
    @State private var busy = false
    @State private var error: String?
    @State private var estimate: MealEstimate?
    @State private var task: Task<Void, Never>?
    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let image = image {
                    Image(uiImage: image).resizable().scaledToFit().frame(maxHeight: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 22))
                } else {
                    Card { EmptyMessage(symbol: "camera.viewfinder", title: "Một tấm ảnh, một bữa ăn", detail: "Chụp rõ toàn bộ đĩa thức ăn. Thêm khối lượng nếu bạn biết để ước tính tốt hơn.") }
                }
                HStack(spacing: 12) {
                    Button { openCamera() } label: { Label("Chụp ảnh", systemImage: "camera.fill").frame(maxWidth: .infinity).padding(14).background(Theme.green.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 16)) }
                    Button { showLibrary = true } label: { Label("Chọn ảnh", systemImage: "photo").frame(maxWidth: .infinity).padding(14).background(Theme.green.opacity(0.12)).clipShape(RoundedRectangle(cornerRadius: 16)) }
                }.disabled(busy)
                TextField("Mô tả khẩu phần, ví dụ: cơm 150 g, gà 100 g", text: $note)
                    .padding(16).background(Theme.card).clipShape(RoundedRectangle(cornerRadius: 16))
                if busy { ProgressView("Đang ước tính dinh dưỡng…").padding() }
                else { PrimaryButton(title: "Ước tính từ ảnh", symbol: "sparkles") { analyze() }.disabled(image == nil) }
                Text("Khi bấm ước tính, ảnh đã giảm kích thước cùng mô tả sẽ được gửi tới OpenAI qua kết nối bảo mật. Ảnh không được lưu trong nhật ký. Cần API key trong Cài đặt; dịch vụ có thể tính phí.")
                    .font(.caption).foregroundColor(.secondary)
                if let estimate = estimate {
                    Card {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Kết quả ước tính", systemImage: "sparkles").font(.headline).foregroundColor(Theme.green)
                            Text(estimate.name).font(.title3.bold())
                            Text("\(estimate.grams.whole) g · \(estimate.calories.whole) kcal").font(.headline)
                            Text(estimate.note).font(.subheadline).foregroundColor(.secondary)
                            NavigationLink { FoodEditor(date: date, estimate: estimate.entry) } label: {
                                Label("Kiểm tra, chỉnh sửa và lưu", systemImage: "checkmark.circle.fill").font(.headline)
                            }
                        }
                    }
                }
            }.padding(20)
        }.background(Theme.background.ignoresSafeArea())
            .keyboardDoneButton()
            .sheet(isPresented: $showLibrary) {
                LibraryPicker { selected in
                    if let selected = selected { image = selected; estimate = nil }
                    showLibrary = false
                }
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraPicker { selected in
                    if let selected = selected { image = selected; estimate = nil }
                    showCamera = false
                }.ignoresSafeArea()
            }
            .alert("Chưa thể xử lý ảnh", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
                Button("Đã hiểu") { error = nil }
            } message: { Text(error ?? "") }
            .onDisappear { task?.cancel(); busy = false }
    }
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            error = "Thiết bị này không có camera khả dụng. Bạn có thể chọn ảnh từ thư viện."; return
        }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: showCamera = true
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    if granted { showCamera = true }
                    else { error = "Cho phép camera trong Cài đặt iPhone → MầmCal để chụp ảnh." }
                }
            }
        default: error = "Cho phép camera trong Cài đặt iPhone → MầmCal để chụp ảnh."
        }
    }
    private func analyze() {
        guard let image = image, let data = MealAI.jpeg(image) else { error = "Hãy chọn ảnh trước."; return }
        busy = true; estimate = nil
        task = Task { @MainActor in
            defer { busy = false }
            do {
                let result = try await MealAI.analyze(jpeg: data, note: note, model: model)
                try Task.checkCancellation()
                estimate = result
            } catch is CancellationError { }
            catch { if !Task.isCancelled { self.error = error.localizedDescription } }
        }
    }
}
