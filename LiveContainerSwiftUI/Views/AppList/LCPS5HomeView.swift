import SwiftUI

struct LCPS5HomeView: View {
    let apps: [LCAppModel]
    let installing: Bool
    let progress: Float
    let onPlay: (LCAppModel) -> Void
    let onInstall: () -> Void
    let onClassic: () -> Void

    @State private var selected: LCAppModel?

    private var current: LCAppModel? {
        if let selected, apps.contains(selected) { return selected }
        return apps.first
    }

    var body: some View {
        ZStack {
            PS5Background()
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Jogos").font(.title3.bold())
                    Spacer()
                    Text(Date(), style: .time).font(.headline)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(apps, id: \.self) { app in
                            tile(app)
                        }
                    }
                    .padding(8)
                }
                Spacer(minLength: 0)
                Text(current?.appInfo.displayName() ?? "Nenhum app instalado")
                    .font(.system(size: 34, weight: .bold))
                    .lineLimit(1)
                if installing {
                    ProgressView(value: Double(min(max(progress, 0), 1)))
                        .frame(maxWidth: 320)
                }
                HStack(spacing: 12) {
                    if let app = current {
                        Button { onPlay(app) } label: {
                            Label("Jogar", systemImage: "play.fill")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(width: 150, height: 46)
                                .background(Capsule().fill(Color.white))
                                .shadow(color: .blue, radius: 10)
                        }
                    }
                    Button(action: onClassic) {
                        Image(systemName: "ellipsis")
                            .frame(width: 46, height: 46)
                            .background(Circle().fill(Color.white.opacity(0.18)))
                    }
                    Button(action: onInstall) {
                        Label("Instalar IPA", systemImage: "plus")
                            .frame(height: 46)
                            .padding(.horizontal, 18)
                            .background(Capsule().fill(Color.white.opacity(0.18)))
                    }
                    .disabled(installing)
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 14)
        }
    }

    private func tile(_ app: LCAppModel) -> some View {
        let active = app == current
        let size: CGFloat = active ? 92 : 70
        return Button {
            withAnimation(.spring()) { selected = app }
        } label: {
            Image(uiImage: app.appInfo.iconIsDarkIcon(false))
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(active ? 1 : 0.2), lineWidth: active ? 3 : 1))
                .shadow(color: active ? .blue : .clear, radius: 12)
        }
        .accessibilityLabel(app.appInfo.displayName())
    }
}

private struct PS5Background: View {
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0, green: 0.01, blue: 0.06),
                                    Color(red: 0.02, green: 0.12, blue: 0.4)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            GeometryReader { geo in
                ForEach(0..<3) { i in
                    Path { p in
                        let w = geo.size.width, h = geo.size.height
                        p.move(to: CGPoint(x: w * (0.5 + 0.08 * CGFloat(i)), y: h))
                        p.addQuadCurve(to: CGPoint(x: w, y: h * (0.1 + 0.27 * CGFloat(i))),
                                       control: CGPoint(x: w * 0.65, y: h * 0.35))
                    }
                    .stroke(Color.blue.opacity(0.8), lineWidth: 3)
                    .shadow(color: .blue, radius: 8)
                }
            }
        }
        .ignoresSafeArea()
    }
}
