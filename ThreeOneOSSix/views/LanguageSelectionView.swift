import SwiftUI

struct LanguageSelectionView: View {
    @State private var selected: AppLanguage = .english
    let onContinue: (AppLanguage) -> Void

    private let choices: [AppLanguage] = [.bengali, .hindi, .english]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black, Color(red: 0.07, green: 0.02, blue: 0.14), Color(red: 0.02, green: 0.12, blue: 0.20)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 240, height: 240)
                .blur(radius: 55)
                .offset(x: -140, y: -250)

            Circle()
                .fill(Color.purple.opacity(0.20))
                .frame(width: 260, height: 260)
                .blur(radius: 65)
                .offset(x: 150, y: 230)

            VStack(spacing: 22) {
                Spacer()

                Image("ATHExternalLogo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 92, height: 92)
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(.white.opacity(0.55), lineWidth: 1))
                    .shadow(color: .cyan.opacity(0.34), radius: 24)

                VStack(spacing: 8) {
                    Text("ATH EXTERNAL")
                        .font(.system(size: 28, weight: .black, design: .rounded))
                        .tracking(2.2)
                        .foregroundStyle(.white)
                    Text("Choose your language")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.62))
                }

                VStack(spacing: 12) {
                    ForEach(choices) { language in
                        Button {
                            selected = language
                        } label: {
                            HStack(spacing: 14) {
                                Text(language.displayName)
                                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: selected == language ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(selected == language ? .cyan : .white.opacity(0.38))
                            }
                            .padding(.horizontal, 18)
                            .frame(height: 58)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(selected == language ? .cyan.opacity(0.8) : .white.opacity(0.16), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 10)

                Button {
                    onContinue(selected)
                } label: {
                    Text("Continue")
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color(red: 0.10, green: 0.50, blue: 0.28), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.72), lineWidth: 1))
                        .shadow(color: Color(red: 0.10, green: 0.50, blue: 0.28).opacity(0.30), radius: 14, y: 6)
                }
                .padding(.top, 8)

                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(maxWidth: 480)
        }
        .preferredColorScheme(.dark)
    }
}
