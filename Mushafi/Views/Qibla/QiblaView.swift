import SwiftUI

struct QiblaView: View {
    @EnvironmentObject private var qiblaService: LocationQiblaService
    @EnvironmentObject private var prayerManager: PrayerScheduleManager

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                statusHeader

                Spacer()

                compassView

                Spacer()

                infoFooter
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AppTheme.groupedBackground)
            .navigationTitle("اتجاه القبلة")
            .onAppear {
                qiblaService.updateFallbackCoordinate(
                    latitude: prayerManager.selectedCity.latitude,
                    longitude: prayerManager.selectedCity.longitude
                )
                qiblaService.requestPermissionAndStart()
            }
        }
    }

    private var statusHeader: some View {
        HStack {
            Image(systemName: qiblaService.isAlignedWithQibla ? "checkmark.seal.fill" : "safari.fill")
                .foregroundStyle(qiblaService.isAlignedWithQibla ? .green : AppTheme.emeraldPrimary)
                .font(.title2)

            VStack(alignment: .leading, spacing: 2) {
                Text(qiblaService.isAlignedWithQibla ? "أنت متجه نحو القبلة" : "وجّه الهاتف نحو الكعبة المشرفة")
                    .font(.headline)
                    .foregroundStyle(qiblaService.isAlignedWithQibla ? .green : .primary)
                Text("زاوية القبلة: \(Int(qiblaService.qiblaBearingDegrees).arabicNumerals)° من الشمال")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var compassView: some View {
        ZStack {
            // Outer Ring
            Circle()
                .stroke(
                    qiblaService.isAlignedWithQibla ? Color.green : AppTheme.emeraldPrimary.opacity(0.3),
                    lineWidth: qiblaService.isAlignedWithQibla ? 6 : 3
                )
                .frame(width: 280, height: 280)
                .background(
                    Circle()
                        .fill(AppTheme.cardBackground)
                        .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
                )

            // Compass Rose Markings
            ForEach(0..<12, id: \.self) { tick in
                Rectangle()
                    .fill(tick % 3 == 0 ? AppTheme.emeraldPrimary : Color.secondary.opacity(0.4))
                    .frame(width: tick % 3 == 0 ? 3 : 1.5, height: tick % 3 == 0 ? 14 : 8)
                    .offset(y: -124)
                    .rotationEffect(.degrees(Double(tick) * 30))
            }
            .rotationEffect(.degrees(-qiblaService.currentHeadingDegrees))

            // North Label
            Text("ش")
                .font(.caption.bold())
                .foregroundStyle(.red)
                .offset(y: -104)
                .rotationEffect(.degrees(-qiblaService.currentHeadingDegrees))

            // Qibla Needle + Kaaba Icon
            VStack(spacing: 4) {
                Image(systemName: "building.2.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.goldAccent)
                Image(systemName: "location.north.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(qiblaService.isAlignedWithQibla ? .green : AppTheme.emeraldPrimary)
            }
            .offset(y: -26)
            .rotationEffect(.degrees(qiblaService.needleRotationDegrees))
            .animation(.easeOut(duration: 0.15), value: qiblaService.needleRotationDegrees)

            // Center Pivot
            Circle()
                .fill(AppTheme.goldAccent)
                .frame(width: 14, height: 14)
        }
    }

    private var infoFooter: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("المسافة إلى مكة")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(Int(qiblaService.distanceToKaabaKm).arabicNumerals) كم")
                    .font(.headline.bold())
                    .foregroundStyle(AppTheme.emeraldPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(spacing: 4) {
                Text("اتجاه البوصلة")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(Int(qiblaService.currentHeadingDegrees).arabicNumerals)°")
                    .font(.headline.bold())
                    .foregroundStyle(AppTheme.emeraldPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}
