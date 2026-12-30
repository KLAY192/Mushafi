import SwiftUI

struct AdhkarListView: View {
    @EnvironmentObject private var adhkarService: AdhkarService
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    overallProgressCard

                    LazyVStack(spacing: 12) {
                        ForEach(adhkarService.categories) { category in
                            NavigationLink {
                                AdhkarDetailView(category: category)
                            } label: {
                                AdhkarCategoryRow(
                                    category: category,
                                    completed: adhkarService.completedRepetitions(for: category),
                                    percentage: adhkarService.completionPercentage(for: category)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(AppTheme.groupedBackground)
            .navigationTitle("الأذكار اليومية")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showResetAlert = true
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                }
            }
            .alert("تصفير عداد الأذكار", isPresented: $showResetAlert) {
                Button("تصفير الكل", role: .destructive) {
                    adhkarService.resetAll()
                }
                Button("إلغاء", role: .cancel) {}
            } message: {
                Text("هل تريد تصفير جميع عدادات الأذكار لليوم؟")
            }
        }
    }

    private var overallProgressCard: some View {
        let pct = adhkarService.overallCompletionPercentage
        return HStack(spacing: 20) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.25), lineWidth: 10)
                Circle()
                    .trim(from: 0, to: min(1.0, pct / 100.0))
                    .stroke(AppTheme.goldAccent, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.45), value: pct)

                VStack(spacing: 2) {
                    Text(String(format: "%.0f%%", pct))
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                    Text("مكتمل")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
            .frame(width: 86, height: 86)

            VStack(alignment: .leading, spacing: 6) {
                Text("إنجازك اليومي للأذكار")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("أتممت \(adhkarService.totalCompletedRepetitions.arabicNumerals) من أصل \(adhkarService.totalRequiredRepetitions.arabicNumerals) تسبيحة وذكر")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                Text(pct >= 100 ? "ما شاء الله! أتممت أذكار اليوم كاملة" : "واصل الذكر، يتجدد العداد يومياً")
                    .font(.caption)
                    .foregroundStyle(AppTheme.goldSoft)
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.headerGradient)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: AppTheme.emeraldPrimary.opacity(0.22), radius: 8, y: 4)
        .padding(.horizontal)
    }
}

private struct AdhkarCategoryRow: View {
    let category: DhikrCategory
    let completed: Int
    let percentage: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 14) {
                Image(systemName: category.iconName)
                    .font(.title2)
                    .foregroundStyle(percentage >= 100 ? AppTheme.goldAccent : AppTheme.emeraldPrimary)
                    .frame(width: 42, height: 42)
                    .background(AppTheme.emeraldPrimary.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 3) {
                    Text(category.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(category.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.0f%%", percentage))
                        .font(.headline.bold())
                        .foregroundStyle(percentage >= 100 ? .green : AppTheme.emeraldPrimary)
                    Text("\(completed.arabicNumerals)/\(category.totalRequiredRepetitions.arabicNumerals)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: percentage, total: 100)
                .tint(percentage >= 100 ? .green : AppTheme.emeraldPrimary)
        }
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
