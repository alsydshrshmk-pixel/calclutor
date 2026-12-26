import SwiftUI

struct SecretFileItem: Identifiable, Hashable {
    let id = UUID()
    let url: URL
    var name: String { url.lastPathComponent }
    var sizeString: String {
        guard let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize else { return "" }
        return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
    }
}

struct SecretFileManagerView: View {
    @State private var files: [SecretFileItem] = []
    @State private var showDocPicker = false
    @State private var showPhotoPicker = false
    @State private var showNewNote = false
    @State private var noteTitle = ""
    @State private var noteBody = ""
    @State private var previewURL: URL?

    private var vaultURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let vault = docs.appendingPathComponent("SecretVault", isDirectory: true)
        if !FileManager.default.fileExists(atPath: vault.path) {
            try? FileManager.default.createDirectory(at: vault, withIntermediateDirectories: true)
        }
        return vault
    }

    var body: some View {
        NavigationView {
            List {
                if files.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "folder.badge.plus").font(.system(size: 50)).foregroundColor(.gray)
                        Text("الخزنة فارغة").font(.headline)
                        Text("أضف صوراً أو ملفات أو ملاحظات سرية هنا").font(.caption).foregroundColor(.secondary)
                    }.frame(maxWidth: .infinity).padding(.vertical, 40)
                } else {
                    ForEach(files) { item in
                        Button(action: { previewURL = item.url }) {
                            HStack {
                                Image(systemName: iconForFile(item.url)).foregroundColor(.orange).font(.title2).frame(width: 32)
                                VStack(alignment: .leading) {
                                    Text(item.name).foregroundColor(.primary).lineLimit(1)
                                    if !item.sizeString.isEmpty {
                                        Text(item.sizeString).font(.caption).foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundColor(.gray)
                            }
                        }
                    }.onDelete(perform: deleteFiles)
                }
            }
            .navigationTitle("مدير الملفات الخفي")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: { showPhotoPicker = true }) { Label("استيراد صور / فيديو", systemImage: "photo.on.rectangle") }
                        Button(action: { showDocPicker = true }) { Label("استيراد ملفات", systemImage: "doc.badge.plus") }
                        Button(action: { showNewNote = true }) { Label("إنشاء ملف نصي", systemImage: "note.text.badge.plus") }
                    } label: {
                        Image(systemName: "plus.circle.fill").font(.title2).foregroundColor(.orange)
                    }
                }
            }
            .onAppear(perform: loadFiles)
            .sheet(isPresented: $showDocPicker) { DocumentPicker(vaultURL: vaultURL, onComplete: loadFiles) }
            .sheet(isPresented: $showPhotoPicker) { PhotoPicker(vaultURL: vaultURL, onComplete: loadFiles) }
            .sheet(isPresented: $showNewNote) {
                NavigationView {
                    Form {
                        TextField("اسم الملف (مثال: secret.txt)", text: $noteTitle)
                        TextEditor(text: $noteBody).frame(height: 200)
                    }
                    .navigationTitle("ملف نصي جديد")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { showNewNote = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("حفظ") { saveNote(); showNewNote = false }
                        }
                    }
                }
            }
            .sheet(item: Binding(get: { previewURL.map { PreviewWrapper(url: $0) } }, set: { previewURL = $0?.url })) { w in
                QuickLookPreview(url: w.url)
            }
        }
    }

    private func loadFiles() {
        let urls = (try? FileManager.default.contentsOfDirectory(at: vaultURL, includingPropertiesForKeys: [.fileSizeKey], options: .skipsHiddenFiles)) ?? []
        files = urls.map { SecretFileItem(url: $0) }.sorted { $0.name < $1.name }
    }

    private func deleteFiles(at offsets: IndexSet) {
        for idx in offsets { try? FileManager.default.removeItem(at: files[idx].url) }
        loadFiles()
    }

    private func saveNote() {
        let t = noteTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = t.isEmpty ? "note_\(Int(Date().timeIntervalSince1970)).txt" : (t.hasSuffix(".txt") ? t : "\(t).txt")
        try? noteBody.write(to: vaultURL.appendingPathComponent(name), atomically: true, encoding: .utf8)
        noteTitle = ""; noteBody = ""; loadFiles()
    }

    private func iconForFile(_ url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "jpg", "jpeg", "png", "heic", "gif": return "photo"
        case "mp4", "mov", "m4v": return "video"
        case "pdf": return "doc.richtext"
        case "txt", "md": return "doc.text"
        default: return "doc"
        }
    }
}

struct PreviewWrapper: Identifiable { let id = UUID(); let url: URL }
