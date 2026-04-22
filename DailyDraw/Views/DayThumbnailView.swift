import SwiftUI

struct DayThumbnailView: View {
    let date: Date
    let isInMonth: Bool
    let isToday: Bool
    let hasDrawing: Bool
    private let cellHeight: CGFloat = 92

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 6) {
                Text(date, format: .dateTime.day())
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(isInMonth ? .primary : .secondary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if hasDrawing {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 2, height: 2)
                        .accessibilityLabel("Drawing available")
                }
            }

            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .frame(height: cellHeight)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(isToday ? Color.accentColor : Color.clear, lineWidth: 2)
        }
        .opacity(isInMonth ? 1 : 0.45)
        .clipped()
    }
}
