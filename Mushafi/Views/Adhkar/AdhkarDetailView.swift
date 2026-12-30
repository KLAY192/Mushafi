import SwiftUI
import UIKit

struct AdhkarDetailView: View {
    @EnvironmentObject private var adhkarService: AdhkarService
    let category: DhikrCategory

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactSuccess = UINotificationFeedbackGenerator()

    var body: some View {
        let pct = adhkarService.completionPercentage(for: category)
        ScrollView {
            VStack(spacing: 14) {
                // Category Progress Banner
                VStack(spacing: 8) {
                    HStack {
                        Text("نسبة إنجاز \(category.title)")
                            .font(.subheadline.bold())
                        Spacer()
                        Text(String(format: "%.1f%%", pct))
                            .font(.headline.bold())
                            .foregroundStyle(AppTheme.emeraldPrimary)
                    }
                    ProgressView(value: pct, total: 100)
                        .tint(pct >= 100 ? .green : AppTheme.emeraldPrimary)
                    HStack {
                        Text("المتبقي: \((category.totalRequiredRepetitions - adhkarService.completedRepetitions(for: category)).arabicNumerals)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("المنجز: \(adhkarService.completedRepetitions(for: category).arabicNumerals) / \(category.totalRequiredRepetitions.arabicNumerals)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding()
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.horizontal)

                ForEach(category.items) { item in
                    let current = adhkarService.count(for: item)
                    let done = current >= item.targetCount

                    Button {
                        if !done {
                            adhkarService.increment(item)
                            if current + 1 >= item.targetCount {
                                impactSuccess.notificationOccurred(.success)
                            } else {
                                impactLight.impactOccurred()
                            }
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(item.text)
                                .font(.title3)
                                .lineSpacing(8)
                                .foregroundStyle(done ? .secondary : .primary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            Divider()

                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(item.reference)
                                        .font(.caption.bold())
                                        .foregroundStyle(AppTheme.emeraldPrimary)
                                    Text(item.virtue)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                // Counter Badge
                                HStack(spacing: 8) {
                                    if current > 0 {
                                        Button {
                                            adhkarService.resetItem(item)
                                        } label: {
                                            Image(systemName: "arrow.counterclockwise.circle")
                                                .font(.title3)
                                                .foregroundStyle(.secondary)
                                        }
                                        .buttonStyle(.borderless)
                                    }

                                    ZStack {
                                        Circle()
                                            .stroke(AppTheme.emeraldPrimary.opacity(0.2), lineWidth: 4)
                                        Circle()
                                            .trim(from: 0, to: Double(current) / Double(max(1, item.targetCount)))
                                            .stroke(done ? Color.green : AppTheme.emeraldPrimary, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                            .rotationEffect(.degrees(-90))

                                        if done {
                                            Image(systemName: "checkmark")
                                                .font(.subheadline.bold())
                                                .foregroundStyle(.green)
                                        } else {
                                            Text("\((item.targetCount - current).arabicNumerals)")
                                                .font(.subheadline.bold())
                                                .foregroundStyle(AppTheme.emeraldPrimary)
                                        }
                                    }
                                    .frame(width: 44, height: 44)
                                }
                            }
                        }
                        .padding()
                        .background(done ? AppTheme.emeraldPrimary.opacity(0.06) : AppTheme.cardBackground)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(done ? Color.green.opacity(0.35) : Color.clear, lineWidth: 1.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .background(AppTheme.groupedBackground)
        .navigationTitle(category.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("تصفير") {
                    adhkarService.resetCategory(category)
                }
            }
        }
    }
}
