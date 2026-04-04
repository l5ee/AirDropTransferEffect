import PhotosUI
import SwiftUI

struct ContentView: View {
    private let animationDuration: Double = 2.0

    @State private var isAnimating = false
    @State private var animationStartDate: Date?
    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var selectedUIImage: UIImage?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: !isAnimating)) { timeline in
            let time = shaderTime(at: timeline.date)

            ZStack(alignment: .bottom) {
                animatedSurface(time: time)

                VStack(spacing: 12) {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("选择背景图", systemImage: "photo.on.rectangle")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: 280)
                            .padding(.vertical, 14)
                            .background(.black.opacity(0.72), in: Capsule())
                    }
                    .buttonStyle(.plain)

                    Button {
                        animationStartDate = .now
                        isAnimating = true
                    } label: {
                        Text(isAnimating ? "播放中..." : "播放动画")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: 280)
                            .padding(.vertical, 16)
                            .background(.black.opacity(0.82), in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .disabled(isAnimating)
                }
                .padding(.bottom, 44)
            }
            .ignoresSafeArea()
        }
        .task(id: selectedPhotoItem) {
            guard let selectedPhotoItem else { return }
            guard let data = try? await selectedPhotoItem.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else { return }
            await MainActor.run {
                selectedUIImage = image
            }
        }
    }

    @ViewBuilder
    private func animatedSurface(time: Float) -> some View {
        let source = SourcePhotoView(selectedUIImage: selectedUIImage)
            .drawingGroup()

        if isAnimating {
            source
                .scaleEffect(x: 1, y: -1)
                .visualEffect { content, proxy in
                    content.layerEffect(
                        Shader(
                            function: ShaderFunction(library: .default, name: "airdrop"),
                            arguments: [
                                .float(time),
                                .float2(Float(proxy.size.width), Float(proxy.size.height))
                            ]
                        ),
                        maxSampleOffset: CGSize(width: 180, height: 180)
                    )
                }
        } else {
            source
        }
    }

    private func shaderTime(at date: Date) -> Float {
        guard isAnimating, let animationStartDate else { return 0 }

        let elapsed = date.timeIntervalSince(animationStartDate)
        let clamped = min(max(elapsed, 0), animationDuration)

        if elapsed >= animationDuration {
            DispatchQueue.main.async {
                isAnimating = false
                self.animationStartDate = nil
            }
        }

        return Float(clamped)
    }
}

private struct SourcePhotoView: View {
    let selectedUIImage: UIImage?

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                if let selectedUIImage {
                    Image(uiImage: selectedUIImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: width, height: height)
                } else {
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.93, blue: 0.89),
                            Color(red: 0.84, green: 0.83, blue: 0.79),
                            Color(red: 0.56, green: 0.34, blue: 0.18),
                            Color(red: 0.23, green: 0.12, blue: 0.06)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                    VStack(spacing: 0) {
                        ZStack(alignment: .topLeading) {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.white, Color(red: 0.78, green: 0.79, blue: 0.76)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: height * 0.36)

                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color.black.opacity(0.26))
                                .frame(width: width * 0.54, height: height * 0.16)
                                .blur(radius: 18)
                                .offset(x: width * 0.32, y: height * 0.04)

                            Rectangle()
                                .fill(Color.white.opacity(0.96))
                                .frame(height: 16)
                                .offset(y: height * 0.22)
                        }

                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.34, green: 0.18, blue: 0.09),
                                        Color(red: 0.50, green: 0.29, blue: 0.13)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    }

                    Ellipse()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 0.84, green: 0.84, blue: 0.82),
                                    Color(red: 0.58, green: 0.58, blue: 0.58),
                                    Color(red: 0.15, green: 0.15, blue: 0.15)
                                ],
                                center: .center,
                                startRadius: 30,
                                endRadius: 260
                            )
                        )
                        .frame(width: width * 0.78, height: height * 0.42)
                        .rotationEffect(.degrees(24))
                        .offset(x: -width * 0.08, y: height * 0.16)

                    Ellipse()
                        .fill(Color.black.opacity(0.52))
                        .frame(width: width * 0.28, height: height * 0.20)
                        .rotationEffect(.degrees(-10))
                        .offset(x: width * 0.05, y: height * 0.18)

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.91, green: 0.90, blue: 0.88),
                                    Color(red: 0.67, green: 0.70, blue: 0.79)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: width * 0.26)
                        .offset(x: width * 0.18, y: height * 0.08)

                    Triangle()
                        .fill(Color(red: 0.62, green: 0.34, blue: 0.22))
                        .frame(width: width * 0.06, height: height * 0.06)
                        .rotationEffect(.degrees(-10))
                        .offset(x: width * 0.10, y: height * 0.00)

                    Triangle()
                        .fill(Color(red: 0.62, green: 0.34, blue: 0.22))
                        .frame(width: width * 0.06, height: height * 0.06)
                        .rotationEffect(.degrees(10))
                        .offset(x: width * 0.24, y: height * 0.00)

                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                        .frame(width: width * 0.24, height: height * 0.09)
                        .rotationEffect(.degrees(50))
                        .offset(x: -width * 0.34, y: height * 0.35)

                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(Color.black.opacity(0.55))
                        .frame(width: width * 0.30, height: height * 0.08)
                        .rotationEffect(.degrees(-22))
                        .offset(x: width * 0.18, y: height * 0.38)

                    Rectangle()
                        .fill(Color.white.opacity(0.14))
                        .frame(width: width * 0.18, height: height)
                        .rotationEffect(.degrees(16))
                        .blur(radius: 30)
                        .offset(x: width * 0.08)
                }
            }
            .clipped()
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.maxY),
            control: CGPoint(x: rect.midX, y: rect.maxY * 0.72)
        )
        path.closeSubpath()
        return path
    }
}

#Preview {
    ContentView()
}
