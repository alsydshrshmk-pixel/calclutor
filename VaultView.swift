import SwiftUI

struct VaultView: View {
    @Binding var isUnlocked: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "lock.open.fill")
                        .foregroundColor(.orange)
                    Text("الخزنة السرية")
                        .font(.headline)
                }
                Spacer()
                Button(action: {
                    withAnimation {
                        isUnlocked = false
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "lock.fill")
                        Text("إغلاق")
                    }
                    .font(.subheadline.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemBackground))

            TabView {
                SecretBrowserView()
                    .tabItem {
                        Label("المتصفح الخفي", systemImage: "safari.fill")
                    }

                SecretFileManagerView()
                    .tabItem {
                        Label("مدير الملفات", systemImage: "folder.fill")
                    }
            }
            .accentColor(.orange)
        }
    }
}
