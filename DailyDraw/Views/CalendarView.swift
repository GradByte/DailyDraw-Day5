import SwiftUI

struct CalendarView: View {
    @ObservedObject var viewModel: CalendarViewModel
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 7)
    private let calendar = Calendar.current
    private let dayCellHeight: CGFloat = 92

    var body: some View {
        VStack(spacing: 12) {
            monthHeader

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(weekdaySymbols, id: \.self) { day in
                    Text(day)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }

                ForEach(viewModel.monthGridDays(), id: \.isoDateKey) { date in
                    NavigationLink {
                        DrawingDetailView(
                            date: date,
                            isReadOnly: !calendar.isDateInToday(date),
                            onDismiss: { Task { await viewModel.refresh() } }
                        )
                    } label: {
                        DayThumbnailView(
                            date: date,
                            isInMonth: viewModel.isInDisplayedMonth(date),
                            isToday: calendar.isDateInToday(date),
                            hasDrawing: viewModel.hasDrawing(on: date)
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: dayCellHeight)
                        .clipped()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var weekdaySymbols: [String] {
        calendar.shortStandaloneWeekdaySymbols
    }

    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation(.smooth) { viewModel.goToPreviousMonth() }
            } label: {
                Image(systemName: "chevron.left")
            }

            Spacer()
            Text(viewModel.displayedMonth, format: .dateTime.month(.wide).year())
                .font(.headline)
            Spacer()

            Button {
                withAnimation(.smooth) { viewModel.goToNextMonth() }
            } label: {
                Image(systemName: "chevron.right")
            }
        }
    }
}
