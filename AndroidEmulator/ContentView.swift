import SwiftUI
import UniformTypeIdentifiers

private enum EmulationMode: String, CaseIterable, Identifiable {
    case basic = "Обычная"
    case jit = "Через JIT"
    var id: String { rawValue }
    var detail: String {
        switch self {
        case .basic: return "Без JIT. Скорость эмуляции может быть ограничена."
        case .jit: return "Требует отдельно доступного JIT. Приложение не включает JIT самостоятельно."
        }
    }
    var symbol: String { self == .basic ? "cpu" : "bolt.fill" }
}

struct ContentView: View {
    @State private var isoURL: URL?
    @State private var isDownloading = false
    @State private var downloadMessage = "ISO ещё не загружен"
    @State private var showImporter = false
    @State private var showLaunchInfo = false
    @State private var mode: EmulationMode = .basic

    private let isoAddress = URL(string: "https://archive.org/download/androidx86-10-isos/Android%2010%20x86%20%28Eng%29.iso")!

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    header
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 12) {
                            Image(systemName: "phone.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(Color(red: 0.20, green: 0.55, blue: 0.38))
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Android 10 x86").font(.title2.bold())
                                Text("ISO • English").font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        Button(action: downloadISO) {
                            Label(isDownloading ? "Загрузка…" : "Скачать Android", systemImage: "arrow.down.circle.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(MaterialButtonStyle())
                        .disabled(isDownloading)
                        Text(downloadMessage).font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Образ системы").font(.headline)
                        HStack(spacing: 12) {
                            Image(systemName: "doc.zipper").font(.title2).foregroundStyle(.tint)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(isoURL?.lastPathComponent ?? "ISO не выбран")
                                    .font(.subheadline.weight(.semibold)).lineLimit(1)
                                Text(isoURL == nil ? "Скачай образ или выбери его вручную" : "ISO сохранён в приложении")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                        }
                        Button { showImporter = true } label: {
                            Label("Выбрать ISO из Файлов", systemImage: "folder")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(MaterialButtonStyle(secondary: true))
                    }
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Режим эмуляции").font(.headline)
                        ForEach(EmulationMode.allCases) { option in
                            Button { mode = option } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: option.symbol).font(.title3).frame(width: 34).foregroundStyle(Color.accentColor)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(option.rawValue).font(.body.weight(.semibold)).foregroundStyle(.primary)
                                        Text(option.detail).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                                    }
                                    Spacer()
                                    Image(systemName: mode == option ? "largecircle.fill.circle" : "circle")
                                        .foregroundStyle(mode == option ? Color.accentColor : Color.secondary)
                                }
                                .padding(14)
                                .background(mode == option ? Color.accentColor.opacity(0.12) : Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 18))
                                .overlay(RoundedRectangle(cornerRadius: 18).stroke(mode == option ? Color.accentColor.opacity(0.55) : .clear, lineWidth: 1.5))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(18)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28))

                    Button { showLaunchInfo = true } label: {
                        Label("Запустить Android", systemImage: "play.fill").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(MaterialButtonStyle())
                    .disabled(isoURL == nil)

                    Text("Прототип интерфейса: эмуляторное ядро пока не встроено.")
                        .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
                        .padding(.bottom, 12)
                }
                .padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarHidden(true)
            .fileImporter(isPresented: $showImporter,
                          allowedContentTypes: [UTType(filenameExtension: "iso") ?? .data],
                          allowsMultipleSelection: false,
                          onCompletion: handleImport)
            .alert("Эмуляторное ядро не подключено", isPresented: $showLaunchInfo) {
                Button("Понятно", role: .cancel) { }
            } message: {
                Text("ISO выбран, режим «\(mode.rawValue)» сохранён. Для запуска Android нужно встроить совместимый эмуляторный движок. Выбор JIT сам по себе не активирует JIT.")
            }
        }
        .navigationViewStyle(.stack)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("ANDROID EMULATOR").font(.caption.weight(.bold)).tracking(1.5).foregroundStyle(.secondary)
                Text("Твоя Android-среда").font(.largeTitle.bold())
            }
            Spacer()
            Image(systemName: "iphone.gen3").font(.system(size: 30)).foregroundStyle(Color.accentColor)
                .padding(12).background(Color.accentColor.opacity(0.12), in: Circle())
        }
        .padding(.top, 8)
    }

    private func downloadISO() {
        guard !isDownloading else { return }
        isDownloading = true
        downloadMessage = "Подключение к Archive.org…"
        Task {
            do {
                let (temporaryURL, response) = try await URLSession.shared.download(from: isoAddress)
                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    throw URLError(.badServerResponse)
                }
                let destination = documentsDirectory().appendingPathComponent("Android10-x86-English.iso")
                try? FileManager.default.removeItem(at: destination)
                try FileManager.default.moveItem(at: temporaryURL, to: destination)
                await MainActor.run {
                    isoURL = destination
                    downloadMessage = "Загрузка завершена • \(Self.fileSize(at: destination))"
                    isDownloading = false
                }
            } catch {
                await MainActor.run {
                    downloadMessage = "Ошибка загрузки: \(error.localizedDescription)"
                    isDownloading = false
                }
            }
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        do {
            guard let selected = try result.get().first else { return }
            let granted = selected.startAccessingSecurityScopedResource()
            defer { if granted { selected.stopAccessingSecurityScopedResource() } }
            let destination = documentsDirectory().appendingPathComponent(selected.lastPathComponent)
            if selected.standardizedFileURL != destination.standardizedFileURL {
                try? FileManager.default.removeItem(at: destination)
                try FileManager.default.copyItem(at: selected, to: destination)
            }
            isoURL = destination
            downloadMessage = "Импортировано • \(Self.fileSize(at: destination))"
        } catch {
            downloadMessage = "Ошибка импорта: \(error.localizedDescription)"
        }
    }

    private func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private static func fileSize(at url: URL) -> String {
        let bytes = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
        let formatter = ByteCountFormatter()
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }
}

private struct MaterialButtonStyle: ButtonStyle {
    var secondary = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(secondary ? Color.accentColor : Color.white)
            .padding(.vertical, 15).padding(.horizontal, 18)
            .background(secondary ? Color.accentColor.opacity(0.13) : Color.accentColor, in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}
