import SwiftUI

struct OnboardingView: View {
    let onFinish: () -> Void

    @State private var page = 0

    private let pages: [(symbol: String, title: String, body: String)] = [
        (
            "checkmark.seal",
            "Your check\ndoesn't add up",
            "Most hourly workers never verify the math. Overtime gets rounded down. Breaks get deducted that you never took."
        ),
        (
            "clock",
            "Log the shift,\nnot the headache",
            "Start, end, rate. Thirty seconds a day. Everything stays on your phone — no account, no cloud."
        ),
        (
            "chart.bar.doc.horizontal",
            "Know the number\nbefore you ask",
            "Federal, California and New York overtime rules. Day by day, dollar by dollar — and a PDF you can hand to HR."
        )
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.04, green: 0.06, blue: 0.08), Color(red: 0.02, green: 0.03, blue: 0.04)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Color(red: 0.24, green: 0.86, blue: 0.52))
                        Text("ShiftProof")
                            .font(.headline)
                            .foregroundStyle(.white.opacity(0.9))
                    }
                    Spacer()
                    Button("Skip") { onFinish() }
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.55))
                }
                .padding(.horizontal, 28)
                .padding(.top, 10)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        pageView(item)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? Color(red: 0.24, green: 0.86, blue: 0.52) : .white.opacity(0.18))
                            .frame(width: index == page ? 22 : 7, height: 7)
                            .animation(.easeOut(duration: 0.2), value: page)
                    }
                }
                .padding(.bottom, 28)

                Button {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        onFinish()
                    }
                } label: {
                    Text(page < pages.count - 1 ? "Next" : "Add your first shift")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color(red: 0.24, green: 0.86, blue: 0.52), in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(Color(red: 0.02, green: 0.13, blue: 0.07))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 44)
            }
        }
    }

    private func pageView(_ item: (symbol: String, title: String, body: String)) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .fill(Color(red: 0.24, green: 0.86, blue: 0.52).opacity(0.12))
                    .frame(width: 92, height: 92)
                Image(systemName: item.symbol)
                    .font(.system(size: 38, weight: .medium))
                    .foregroundStyle(Color(red: 0.24, green: 0.86, blue: 0.52))
            }
            .padding(.bottom, 44)

            Text(item.title)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)
                .lineSpacing(-2)
                .fixedSize(horizontal: false, vertical: true)

            Text(item.body)
                .font(.system(size: 16))
                .foregroundStyle(.white.opacity(0.62))
                .lineSpacing(5)
                .padding(.top, 18)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 60)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 28)
    }
}

#Preview {
    OnboardingView {}
}
