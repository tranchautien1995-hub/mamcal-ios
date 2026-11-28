import SwiftUI
import UniformTypeIdentifiers

struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}

struct SettingsView: View {
    @EnvironmentObject private var store: JournalStore
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("aiModel") private var model = "gpt-4.1-mini"
    @AppStorage("weeklyReminder") private var reminder = false
    @State private var key = ""
    @State private var keyLoaded = false
    @State private var exporter = false
    @State private var importer = false
    @State private var backup = BackupDocument(data: Data())
    @State private var pendingRestore: Data?
    @State private var message: String?
    @State private var requesting = false
    var body: some View {
        Form {
            Section(header: Text("Giao diện")) {
                Picker("Chế độ", selection: $appearance) {
                    Text("Theo hệ thống").tag("system")
                    Text("Sáng").tag("light")
                    Text("Tối").tag("dark")
                }
            }
            Section(header: Text("Nhận diện món ăn bằng ảnh"), footer: Text("Khóa lưu trong Keychain của iPhone, không nằm trong mã nguồn hoặc bản sao lưu nhật ký. Ảnh chỉ gửi tới OpenAI khi bạn bấm Ước tính. Nhập món và xem lịch không cần mạng hoặc API key.")) {
                SecureField("OpenAI API key", text: $key).textContentType(.password).autocapitalization(.none).disableAutocorrection(true)
                TextField("Model", text: $model).autocapitalization(.none).disableAutocorrection(true)
                Button("Lưu API key") {
                    do { try APIKeyStore.save(key.trimmingCharacters(in: .whitespacesAndNewlines)); message = key.isEmpty ? "Đã xóa API key." : "Đã lưu API key trên iPhone." }
                    catch { message = error.localizedDescription }
                }
                Link("Tạo API key tại OpenAI", destination: URL(string: "https://platform.openai.com/api-keys")!)
                Link("Giá dịch vụ AI", destination: URL(string: "https://openai.com/api/pricing/")!)
            }
            Section(header: Text("Nhắc theo dõi"), footer: Text("Nhắc vào Chủ nhật 20:00 theo giờ iPhone. Nhận xét được tính lại khi mở app, không phụ thuộc vào tác vụ nền.")) {
                Toggle("Nhắc xem lại mỗi tuần", isOn: Binding(get: { reminder }, set: { enabled in
                    guard !requesting else { return }
                    requesting = true
                    Task { @MainActor in
                        defer { requesting = false }
                        do {
                            reminder = try await ReminderService.setEnabled(enabled)
                            if enabled && !reminder { message = "Cho phép thông báo cho MầmCal trong Cài đặt iPhone để nhận nhắc tuần." }
                            ReminderService.refresh(store: store)
                        } catch { message = error.localizedDescription }
                    }
                })).disabled(requesting)
            }
            Section(header: Text("Dữ liệu của bạn"), footer: Text("Nhật ký lưu trên thiết bị. Hãy xuất sao lưu trước khi xóa app hoặc cài lại. Khôi phục sẽ thay thế toàn bộ nhật ký hiện tại; app giữ thêm file gốc trước khi thay thế.")) {
                Button("Xuất bản sao lưu JSON") {
                    do { backup = BackupDocument(data: try store.export()); exporter = true }
                    catch { message = error.localizedDescription }
                }
                Button("Khôi phục từ bản sao lưu") { importer = true }
                if store.locked { Text("Nhật ký đang khóa để giữ an toàn cho file gốc. Khôi phục bản sao lưu hợp lệ để tiếp tục.").font(.footnote).foregroundColor(.red) }
            }
            Section(header: Text("Về MầmCal")) {
                Label("MầmCal 1.1 · iOS 15.1+", systemImage: "leaf.fill").foregroundColor(Theme.green)
                Text("Protein và đạm là cùng một chỉ số. App theo dõi calo, tinh bột, đạm, chất béo, xơ, đường và natri.").font(.footnote)
                Text("Dữ liệu món ăn và kết quả từ ảnh là ước tính tham khảo. Bạn có thể sửa theo nhãn thực phẩm hoặc khẩu phần thực tế.").font(.footnote).foregroundColor(.secondary)
            }
        }.navigationTitle("Cài đặt")
            .keyboardDoneButton()
            .onAppear { if !keyLoaded { key = APIKeyStore.read(); keyLoaded = true } }
            .fileExporter(isPresented: $exporter, document: backup, contentType: .json, defaultFilename: "MamCal-\(DayKey.string(Date()))") { result in
                if case .failure(let error) = result { message = error.localizedDescription }
            }
            .fileImporter(isPresented: $importer, allowedContentTypes: [.json]) { result in
                do {
                    let url = try result.get()
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    let values = try url.resourceValues(forKeys: [.fileSizeKey])
                    guard (values.fileSize ?? 0) < 30_000_000 else { throw StoreError.invalidBackup }
                    let data = try Data(contentsOf: url)
                    let check = try JSONDecoder().decode(Journal.self, from: data)
                    guard check.isValid else { throw StoreError.invalidBackup }
                    pendingRestore = data
                } catch { message = error.localizedDescription }
            }
            .alert("Thay thế nhật ký hiện tại?", isPresented: Binding(get: { pendingRestore != nil }, set: { if !$0 { pendingRestore = nil } })) {
                Button("Khôi phục", role: .destructive) {
                    if let data = pendingRestore, store.restore(data) { message = "Đã khôi phục nhật ký." }
                    pendingRestore = nil
                }
                Button("Hủy", role: .cancel) { pendingRestore = nil }
            } message: { Text("Toàn bộ bữa ăn, cân nặng và mục tiêu sẽ được thay bằng dữ liệu trong file đã chọn.") }
            .alert("Thông báo", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("Đã hiểu") { message = nil }
            } message: { Text(message ?? "") }
    }
}
