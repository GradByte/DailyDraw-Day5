import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var notificationManager: NotificationManager
    @StateObject private var calendarViewModel = CalendarViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                header
                NavigationLink {
                    DrawingDetailView(date: Date(), isReadOnly: false) {
                        Task { await calendarViewModel.refresh() }
                    }
                } label: {
                    Label("Open Today's Canvas", systemImage: "pencil.and.scribble")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.accentColor)

                CalendarView(viewModel: calendarViewModel)
                Spacer()
            }
            .padding()
            .task { await calendarViewModel.refresh() }
            .navigationTitle("DailyDraw")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                            .environmentObject(notificationManager)
                    } label: {
                        Image(systemName: "paintpalette")
                    }
                }
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date(), format: .dateTime.weekday(.wide).month().day())
                    .font(.title3.weight(.semibold))
                Text("One drawing. Every day.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Label("\(calendarViewModel.streakCount)", systemImage: "flame.fill")
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(.orange.opacity(0.15), in: Capsule())
                .foregroundStyle(.orange)
                .glassEffect(.regular, in: Capsule())
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(NotificationManager())
}
