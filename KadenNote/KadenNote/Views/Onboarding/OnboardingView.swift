import SwiftUI

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let description: String
}

private let pages: [OnboardingPage] = [
    OnboardingPage(
        icon: "bell.badge.fill",
        title: "フィルターも電池も、\nまとめて管理",
        description: "家電・日用品ごとの消耗品交換や電池交換のタイミングを、カテゴリ別の標準サイクルで自動管理します。"
    ),
    OnboardingPage(
        icon: "chart.line.uptrend.xyaxis",
        title: "買い替えのタイミングも\n先回りで提案",
        description: "平均使用年数や型落ち・セール時期の傾向をもとに、買い替えを検討する時期をお知らせします。"
    ),
    OnboardingPage(
        icon: "square.stack.3d.up.fill",
        title: "選ぶだけで、\n登録は数秒",
        description: "カテゴリを選ぶと標準サイクルが自動入力されるので、購入日と写真を設定するだけで登録完了です。"
    ),
]

struct OnboardingView: View {
    var onStart: () -> Void

    @State private var pageIndex = 0

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $pageIndex) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))

                Button {
                    if pageIndex < pages.count - 1 {
                        withAnimation { pageIndex += 1 }
                    } else {
                        onStart()
                    }
                } label: {
                    Text(pageIndex < pages.count - 1 ? "次へ" : "はじめる")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.accent)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
                .padding(.top, 12)
            }
        }
        .preferredColorScheme(.dark)
    }
}

private struct OnboardingPageView: View {
    let page: OnboardingPage

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Theme.accent.opacity(0.18))
                    .frame(width: 120, height: 120)
                Image(systemName: page.icon)
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.accent)
            }

            VStack(spacing: 12) {
                Text(page.title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.textPrimary)

                Text(page.description)
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingView(onStart: {})
}
