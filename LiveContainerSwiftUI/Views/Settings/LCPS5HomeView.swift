import SwiftUI
import PhotosUI

struct LCPS5HomeView: View {
    let apps: [LCAppModel]
    let installing: Bool
    let progress: Float
    let onPlay: (LCAppModel) -> Void
    let onInstall: () -> Void
    let onDelete: (LCAppModel, Bool) -> Void
    let onSettings: () -> Void

    @State private var selected: LCAppModel?
    @State private var showFollow = !PS5FollowView.alreadyShown
    @State private var showMedia = false
    @State private var showProfile = false
    @State private var comingSoon = false
    @State private var toDelete: LCAppModel?
    @State private var confirmDelete = false
    @AppStorage("ps5ProfileName") private var profileName = ""
    @State private var photo = PS5Profile.load()

    init(apps: [LCAppModel],
         installing: Bool,
         progress: Float,
         onPlay: @escaping (LCAppModel) -> Void,
         onInstall: @escaping () -> Void,
         onDelete: @escaping (LCAppModel, Bool) -> Void,
         onSettings: @escaping () -> Void) {
        self.apps = apps
        self.installing = installing
        self.progress = progress
        self.onPlay = onPlay
        self.onInstall = onInstall
        self.onDelete = onDelete
        self.onSettings = onSettings
    }

    private var current: LCAppModel? {
        if let selected, apps.contains(selected) { return selected }
        return apps.first
    }

    var body: some View {
        ZStack {
            PS5Background()
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 22) {
                    VStack(spacing: 5) {
                        Text("Jogos").font(.system(size: 19, weight: .bold, design: .rounded))
                        Capsule()
                            .fill(LinearGradient(colors: [.white, Color.blue.opacity(0.9)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 48, height: 3)
                            .shadow(color: .blue.opacity(0.8), radius: 7)
                    }
                    .fixedSize()
                    Button { showMedia = true } label: {
                        Text("Mídia").font(.system(size: 19, weight: .medium, design: .rounded)).foregroundColor(.white.opacity(0.68))
                    }
                    Spacer(minLength: 4)
                    Button { comingSoon = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 18, weight: .semibold))
                            .frame(width: 38, height: 38)
                            .background(.ultraThinMaterial, in: Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.16), lineWidth: 1))
                    }
                    .accessibilityLabel("Configurações")
                    Button { showProfile = true } label: {
                        HStack(spacing: 8) {
                            PS5Avatar(photo: photo, size: 34)
                                .overlay(Circle().stroke(Color.white.opacity(0.65), lineWidth: 1.5))
                            Text(profileName.isEmpty ? "Perfil" : profileName)
                                .font(.system(size: 14, weight: .semibold))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.16), lineWidth: 1))
                    }
                    Text(Date(), style: .time)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                }
                .padding(.top, 3)
                HStack(spacing: 7) {
                    Circle().fill(Color.blue).frame(width: 6, height: 6).shadow(color: .blue, radius: 5)
                    Text("SUA BIBLIOTECA")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(2.1)
                        .foregroundColor(.white.opacity(0.68))
                    Text("•  \(apps.count) JOGOS")
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .tracking(1.1)
                        .foregroundColor(.white.opacity(0.48))
                }
                .padding(.top, 2)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .center, spacing: 16) {
                        ForEach(apps, id: \.self) { app in
                            tile(app)
                        }
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 15)
                }
                .alert("Desinstalar \(toDelete?.appInfo.displayName() ?? "jogo")?", isPresented: $confirmDelete) {
                    Button("Desinstalar e apagar dados", role: .destructive) {
                        if let toDelete { onDelete(toDelete, true) }
                    }
                    Button("Desinstalar e manter dados", role: .destructive) {
                        if let toDelete { onDelete(toDelete, false) }
                    }
                    Button("Cancelar", role: .cancel) {}
                }
                Spacer(minLength: 0)
                if let name = current?.appInfo.displayName() {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("PRONTO PARA JOGAR")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(2.2)
                            .foregroundColor(.white.opacity(0.62))
                        Text(name)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)
                            .shadow(color: .black.opacity(0.8), radius: 8, y: 3)
                    }
                }
                if installing {
                    ProgressView(value: Double(min(max(progress, 0), 1)))
                        .frame(maxWidth: 320)
                }
                HStack(spacing: 12) {
                    if let app = current {
                        Button { onPlay(app) } label: {
                            Label("Jogar", systemImage: "play.fill")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(.black)
                                .frame(width: 154, height: 48)
                                .background(Capsule().fill(LinearGradient(colors: [.white, Color(red: 0.84, green: 0.92, blue: 1)], startPoint: .top, endPoint: .bottom)))
                                .overlay(Capsule().stroke(Color.white.opacity(0.8), lineWidth: 1))
                                .shadow(color: .blue.opacity(0.65), radius: 13, y: 3)
                        }
                    }
                    Menu {
                        Button("Ajustes avançados", action: onSettings)
                    } label: {
                        Image(systemName: "ellipsis")
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Color.black.opacity(0.7)))
                    }
                    Button(action: onInstall) {
                        Label("Instalar IPA", systemImage: "plus")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .frame(height: 48)
                            .padding(.horizontal, 19)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(Capsule().stroke(LinearGradient(colors: [Color.white.opacity(0.55), Color.blue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
                    }
                    .disabled(installing)
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
        }
        .overlay(
            Group {
                if showFollow {
                    PS5FollowView {
                        PS5FollowView.alreadyShown = true
                        showFollow = false
                    }
                }
            }
        )
        .alert("Em breve", isPresented: $comingSoon) {
            Button("OK") {}
        }
        .sheet(isPresented: $showMedia) {
            NavigationView {
                PS5FolderView(folder: PS5Profile.gameFolder, title: "Game Port")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Fechar") { showMedia = false }
                        }
                    }
            }
            .navigationViewStyle(.stack)
        }
        .sheet(isPresented: $showProfile) {
            PS5ProfileView(name: $profileName, photo: $photo) { showProfile = false }
        }
        .onAppear {
            try? FileManager.default.createDirectory(at: PS5Profile.gameFolder, withIntermediateDirectories: true)
        }
    }

    private func tile(_ app: LCAppModel) -> some View {
        let active = app == current
        let size: CGFloat = active ? 104 : 76
        return Button {
            withAnimation(.spring(response: 0.34, dampingFraction: 0.72)) { selected = app }
        } label: {
            ZStack {
                if active {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color.blue.opacity(0.42))
                        .frame(width: size + 14, height: size + 14)
                        .blur(radius: 17)
                }
                Image(uiImage: app.appInfo.iconIsDarkIcon(false))
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: active ? 19 : 15))
                    .overlay(RoundedRectangle(cornerRadius: active ? 19 : 15)
                        .stroke(active ? Color.white : Color.white.opacity(0.24), lineWidth: active ? 2.5 : 1))
                    .overlay(alignment: .bottom) {
                        if active {
                            LinearGradient(colors: [.clear, .black.opacity(0.18)], startPoint: .center, endPoint: .bottom)
                                .clipShape(RoundedRectangle(cornerRadius: 19))
                        }
                    }
                    .shadow(color: active ? .blue.opacity(0.78) : .black.opacity(0.35), radius: active ? 17 : 7, y: active ? 7 : 3)
            }
            .frame(width: size + 14, height: size + 14)
            .scaleEffect(active ? 1.04 : 1)
            .padding(.vertical, active ? 0 : 7)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(app.appInfo.displayName())
        .contextMenu {
            Button(role: .destructive) {
                toDelete = app
                confirmDelete = true
            } label: {
                Label("Desinstalar", systemImage: "trash")
            }
        }
    }
}

private final class PS5BundleToken {}

private struct PS5Background: View {
    private var image: UIImage? {
        Bundle(for: PS5BundleToken.self)
            .path(forResource: "ps5bg", ofType: "jpg")
            .flatMap { UIImage(contentsOfFile: $0) }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                        .clipped()
                }
                LinearGradient(colors: [.clear, .black.opacity(0.6)],
                               startPoint: .center, endPoint: .bottom)
            }
        }
        .ignoresSafeArea()
    }
}

struct PS5TabBarHidden: ViewModifier {
    let hidden: Bool

    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.toolbar(hidden ? .hidden : .visible, for: .tabBar)
        } else {
            content
        }
    }
}

private enum PS5Profile {
    static var documents: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    static var gameFolder: URL { documents.appendingPathComponent("Game Port", isDirectory: true) }
    static var photoURL: URL { documents.appendingPathComponent(".ps5profile.jpg") }
    static func load() -> UIImage? { UIImage(contentsOfFile: photoURL.path) }
}

private struct PS5Avatar: View {
    let photo: UIImage?
    let size: CGFloat

    var body: some View {
        Group {
            if let photo {
                Image(uiImage: photo).resizable().scaledToFill()
            } else {
                Image(systemName: "person.crop.circle.fill").resizable()
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

private struct PS5ProfileView: View {
    @Binding var name: String
    @Binding var photo: UIImage?
    let close: () -> Void

    var body: some View {
        NavigationView {
            Form {
                HStack {
                    Spacer()
                    PS5Avatar(photo: photo, size: 96)
                    Spacer()
                }
                if #available(iOS 16.0, *) {
                    PS5PhotoButton(photo: $photo)
                }
                TextField("Nome do perfil", text: $name)
            }
            .navigationTitle("Perfil")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK", action: close)
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

@available(iOS 16.0, *)
private struct PS5PhotoButton: View {
    @Binding var photo: UIImage?
    @State private var item: PhotosPickerItem?

    var body: some View {
        PhotosPicker("Escolher foto", selection: $item, matching: .images)
            .onChange(of: item) { newItem in
                Task { @MainActor in
                    guard let data = try? await newItem?.loadTransferable(type: Data.self),
                          let image = UIImage(data: data) else { return }
                    photo = image
                    try? image.jpegData(compressionQuality: 0.8)?.write(to: PS5Profile.photoURL)
                }
            }
    }
}

private struct PS5FolderView: View {
    let folder: URL
    let title: String
    @State private var items: [URL] = []
    @State private var newName = ""

    var body: some View {
        List {
            Section {
                HStack {
                    TextField("Nova pasta de jogo", text: $newName)
                    Button("Criar") { create() }
                        .disabled(newName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                Button("Abrir no app Arquivos") { openInFiles() }
            }
            Section {
                if items.isEmpty {
                    Text("Pasta vazia").foregroundColor(.secondary)
                }
                ForEach(items, id: \.self) { url in
                    if url.hasDirectoryPath {
                        NavigationLink {
                            PS5FolderView(folder: url, title: url.lastPathComponent)
                        } label: {
                            Label(url.lastPathComponent, systemImage: "folder.fill")
                        }
                    } else {
                        Label(url.lastPathComponent, systemImage: "doc")
                    }
                }
            }
        }
        .navigationTitle(title)
        .onAppear { reload() }
    }

    private func reload() {
        let found = (try? FileManager.default.contentsOfDirectory(
            at: folder, includingPropertiesForKeys: nil, options: .skipsHiddenFiles)) ?? []
        items = found.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func create() {
        let clean = newName.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "/", with: "-")
        if clean != "." && clean != ".." {
            try? FileManager.default.createDirectory(
                at: folder.appendingPathComponent(clean), withIntermediateDirectories: true)
        }
        newName = ""
        reload()
    }

    private func openInFiles() {
        var parts = URLComponents(url: folder, resolvingAgainstBaseURL: false)
        parts?.scheme = "shareddocuments"
        if let url = parts?.url {
            UIApplication.shared.open(url)
        }
    }
}

private struct PS5FollowView: View {
    static var alreadyShown = false
    let onContinue: () -> Void

    private var logo: UIImage? {
        Bundle(for: PS5BundleToken.self)
            .path(forResource: "ps5logo", ofType: "jpg")
            .flatMap { UIImage(contentsOfFile: $0) }
    }

    var body: some View {
        ZStack {
            PS5Background()
            Color.black.opacity(0.75).ignoresSafeArea()
            VStack(spacing: 12) {
                if let logo {
                    Image(uiImage: logo)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 170)
                        .clipShape(RoundedRectangle(cornerRadius: 28))
                }
                Text("Siga @denilson_13sp")
                    .font(.title2.bold())
                Button {
                    if let url = URL(string: "https://www.instagram.com/denilson_13sp/") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    Label("Seguir no Instagram", systemImage: "camera.fill")
                        .font(.headline)
                        .frame(width: 260, height: 48)
                        .background(Capsule().fill(LinearGradient(
                            colors: [.purple, .pink, .orange],
                            startPoint: .leading, endPoint: .trailing)))
                }
                Button("Continuar", action: onContinue)
                    .frame(width: 260, height: 36)
            }
            .foregroundColor(.white)
            .padding()
        }
    }
}
