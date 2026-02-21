import Foundation
import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    var subtitle: String?
    let icon: String
    let color: Color

    // MARK: - Private Constants
    private let rotationAngle: Double = -15
    private let cornerRadius: CGFloat = 30
    private let backgroundOpacity: Double = 0.8
    private let shadowOpacity: Double = 0.1
    private let shadowRadius: CGFloat = 20
    private let shadowY: CGFloat = 10
    private let titleTracking: CGFloat = 2

    private let iconXOffsetRatio: CGFloat = 0.35
    private let iconYOffsetRatio: CGFloat = -0.05
    private var iconSizeRatio: CGFloat { 1 - iconXOffsetRatio }
    private let iconColorStartOpacity: Double = 0.0
    private let iconColorEndOpacity: Double = 0.9

    // MARK: - Body

    var body: some View {
        // Use GeometryReader at the top level to replace UIScreen.main
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground)).opacity(backgroundOpacity)
                    .shadow(
                        color: .black.opacity(shadowOpacity), radius: shadowRadius, x: 0, y: shadowY
                    )

                backgroundImage(containerSize: proxy.size)
                foregroundContent(containerSize: proxy.size)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .frame(height: 150)
    }

    // MARK: - Sub Views

    private func backgroundImage(containerSize: CGSize) -> some View {
        let iconFontSize = containerSize.width * iconSizeRatio

        return Image(systemName: icon)
            .font(.system(size: iconFontSize, weight: .black))
            .foregroundStyle(
                LinearGradient(
                    colors: [
                        color.opacity(iconColorStartOpacity),
                        color.opacity(iconColorEndOpacity),
                    ],
                    startPoint: .bottomLeading,
                    endPoint: .topTrailing
                )
            )
            .rotationEffect(.degrees(rotationAngle))
            .offset(
                x: containerSize.width * iconXOffsetRatio,
                y: containerSize.height * iconYOffsetRatio
            )
    }

    private func foregroundContent(containerSize size: CGSize) -> some View {
        let valueFontSize = size.height * 0.22
        let headingFontSize = size.height * 0.1
        let horizontalPad = size.height * 0.12
        let topPad = size.height * 0.25
        let maxWidth = size.width * 0.8

        return VStack(alignment: .leading, spacing: 4) {
            Color.clear.frame(height: topPad)

            Text(value)
                .font(.system(size: valueFontSize, weight: .heavy, design: .rounded))
                .foregroundStyle(.primary)
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            Text(title)
                .font(.system(size: headingFontSize, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .textCase(.uppercase)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: maxWidth, maxHeight: .infinity, alignment: .topLeading)
        .padding(.horizontal, horizontalPad)
    }
}
