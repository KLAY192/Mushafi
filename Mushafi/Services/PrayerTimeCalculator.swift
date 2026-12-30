import Foundation
import Combine

struct PrayerTimeCalculator {
    private static func deg2rad(_ d: Double) -> Double { d * .pi / 180.0 }
    private static func rad2deg(_ r: Double) -> Double { r * 180.0 / .pi }

    private static func fixAngle(_ a: Double) -> Double {
        var res = a.truncatingRemainder(dividingBy: 360.0)
        if res < 0 { res += 360.0 }
        return res
    }

    private static func fixHour(_ h: Double) -> Double {
        var res = h.truncatingRemainder(dividingBy: 24.0)
        if res < 0 { res += 24.0 }
        return res
    }

    /// Computes accurate prayer times for a specific calendar day, coordinate, timezone, and calculation method.
    static func calculatePrayerTimes(
        for date: Date,
        latitude: Double,
        longitude: Double,
        timeZone: TimeZone,
        method: CalculationMethod
    ) -> [PrayerTimeItem] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let year = comps.year ?? 2026
        let month = comps.month ?? 1
        let day = comps.day ?? 1

        var y = Double(year)
        var m = Double(month)
        if m <= 2 {
            y -= 1
            m += 12
        }
        let a = floor(y / 100.0)
        let b = 2.0 - a + floor(a / 4.0)
        let jd = floor(365.25 * (y + 4716.0)) + floor(30.6001 * (m + 1.0)) + Double(day) + b - 1524.5

        let d = jd - 2451545.0 + 0.5
        let g = fixAngle(357.529 + 0.98560028 * d)
        let q = fixAngle(280.459 + 0.98564736 * d)
        let l = fixAngle(q + 1.915 * sin(deg2rad(g)) + 0.020 * sin(deg2rad(2 * g)))
        let e = 23.439 - 0.00000036 * d

        let ra = rad2deg(atan2(cos(deg2rad(e)) * sin(deg2rad(l)), cos(deg2rad(l)))) / 15.0
        let raFixed = fixHour(ra)
        let decl = rad2deg(asin(sin(deg2rad(e)) * sin(deg2rad(l))))

        var eqt = q / 15.0 - raFixed
        if eqt > 12 { eqt -= 24 }
        if eqt < -12 { eqt += 24 }

        let tzHours = Double(timeZone.secondsFromGMT(for: date)) / 3600.0
        let dhuhrHour = fixHour(12.0 + tzHours - longitude / 15.0 - eqt)

        func hourAngle(altitudeDeg: Double) -> Double {
            let latRad = deg2rad(latitude)
            let declRad = deg2rad(decl)
            let altRad = deg2rad(altitudeDeg)
            let cosHA = (sin(altRad) - sin(latRad) * sin(declRad)) / (cos(latRad) * cos(declRad))
            let clamped = max(-1.0, min(1.0, cosHA))
            return rad2deg(acos(clamped)) / 15.0
        }

        let sunriseHour = dhuhrHour - hourAngle(altitudeDeg: -0.8333)
        let sunsetHour = dhuhrHour + hourAngle(altitudeDeg: -0.8333)
        let fajrHour = dhuhrHour - hourAngle(altitudeDeg: -method.fajrAngle)

        let asrAlt = rad2deg(atan(1.0 / (1.0 + tan(deg2rad(abs(latitude - decl))))))
        let asrHour = dhuhrHour + hourAngle(altitudeDeg: asrAlt)

        let ishaHour: Double
        if let interval = method.ishaIntervalMinutes {
            ishaHour = sunsetHour + Double(interval) / 60.0
        } else {
            let angle = method.ishaAngle ?? 17.0
            ishaHour = dhuhrHour + hourAngle(altitudeDeg: -angle)
        }

        func dateFromHour(_ hourValue: Double) -> Date {
            let totalMinutes = Int((fixHour(hourValue) * 60.0).rounded())
            let h = totalMinutes / 60
            let min = totalMinutes % 60
            var c = comps
            c.hour = h
            c.minute = min
            c.second = 0
            return calendar.date(from: c) ?? date
        }

        return [
            PrayerTimeItem(name: .fajr, time: dateFromHour(fajrHour)),
            PrayerTimeItem(name: .sunrise, time: dateFromHour(sunriseHour)),
            PrayerTimeItem(name: .dhuhr, time: dateFromHour(dhuhrHour)),
            PrayerTimeItem(name: .asr, time: dateFromHour(asrHour)),
            PrayerTimeItem(name: .maghrib, time: dateFromHour(sunsetHour)),
            PrayerTimeItem(name: .isha, time: dateFromHour(ishaHour))
        ]
    }
}

@MainActor
final class PrayerScheduleManager: ObservableObject {
    @Published private(set) var todayPrayers: [PrayerTimeItem] = []
    @Published private(set) var nextPrayer: PrayerTimeItem?
    @Published private(set) var timeRemainingText: String = ""
    @Published private(set) var nextPrayerProgress: Double = 0.0
    @Published private(set) var lastUpdatedDay: Date = Date()
    @Published private(set) var lastOnlineSyncDate: Date?
    @Published private(set) var isSyncingOnline: Bool = false
    @Published private(set) var syncSourceLabel: String = "تقويم أم القرى (تحديث يومي)"

    @Published var selectedCity: CityPreset {
        didSet {
            saveCity()
            cachedOnlineTimesByDay.removeAll()
            refreshTodayPrayers()
            Task { await syncTodayPrayersOnline() }
        }
    }

    @Published var calculationMethod: CalculationMethod {
        didSet {
            UserDefaults.standard.set(calculationMethod.rawValue, forKey: Keys.method)
            cachedOnlineTimesByDay.removeAll()
            refreshTodayPrayers()
            Task { await syncTodayPrayersOnline() }
        }
    }

    @Published var useGPSLocation: Bool {
        didSet {
            UserDefaults.standard.set(useGPSLocation, forKey: Keys.useGPS)
            cachedOnlineTimesByDay.removeAll()
            refreshTodayPrayers()
            Task { await syncTodayPrayersOnline() }
        }
    }

    var gpsLatitude: Double?
    var gpsLongitude: Double?

    private var cachedOnlineTimesByDay: [String: [PrayerTimeItem]] = [:]
    private var timer: AnyCancellable?
    private var dayChangeObserver: AnyCancellable?

    private enum Keys {
        static let city = "prayer_selected_city"
        static let method = "prayer_calculation_method"
        static let useGPS = "prayer_use_gps"
        static let lastOnlineSync = "prayer_last_online_sync"
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Keys.city),
           let decoded = try? JSONDecoder().decode(CityPreset.self, from: data) {
            self.selectedCity = decoded
        } else {
            self.selectedCity = CityPreset.presets[1] // المدينة المنورة
        }

        if let rawMethod = UserDefaults.standard.string(forKey: Keys.method),
           let method = CalculationMethod(rawValue: rawMethod) {
            self.calculationMethod = method
        } else {
            self.calculationMethod = .ummAlQura
        }

        self.useGPSLocation = UserDefaults.standard.bool(forKey: Keys.useGPS)
        self.lastOnlineSyncDate = UserDefaults.standard.object(forKey: Keys.lastOnlineSync) as? Date

        refreshTodayPrayers()
        startTimers()

        Task {
            await syncTodayPrayersOnline()
        }
    }

    func updateGPSCoordinates(latitude: Double, longitude: Double) {
        gpsLatitude = latitude
        gpsLongitude = longitude
        if useGPSLocation {
            refreshTodayPrayers()
            Task { await syncTodayPrayersOnline() }
        }
    }

    func prayers(for date: Date) -> [PrayerTimeItem] {
        let key = dayKey(for: date)
        if let online = cachedOnlineTimesByDay[key], !online.isEmpty {
            return online
        }

        let lat = (useGPSLocation ? gpsLatitude : nil) ?? selectedCity.latitude
        let lon = (useGPSLocation ? gpsLongitude : nil) ?? selectedCity.longitude
        let tz = useGPSLocation ? TimeZone.current : (TimeZone(identifier: selectedCity.timeZoneIdentifier) ?? .current)

        return PrayerTimeCalculator.calculatePrayerTimes(
            for: date,
            latitude: lat,
            longitude: lon,
            timeZone: tz,
            method: calculationMethod
        )
    }

    func refreshTodayPrayers() {
        let now = Date()
        lastUpdatedDay = now
        todayPrayers = prayers(for: now)
        updateCountdown()
    }

    /// Syncs daily prayer timings from the online Umm Al-Qura / AlAdhan endpoint (matching Al-Mosaly's official timings) with automatic offline fallback.
    func syncTodayPrayersOnline() async {
        guard !isSyncingOnline else { return }
        isSyncingOnline = true
        defer { isSyncingOnline = false }

        let now = Date()
        let lat = (useGPSLocation ? gpsLatitude : nil) ?? selectedCity.latitude
        let lon = (useGPSLocation ? gpsLongitude : nil) ?? selectedCity.longitude
        let methodId = alAdhanMethodId(for: calculationMethod)

        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "dd-MM-yyyy"
        let dateStr = formatter.string(from: now)

        guard let url = URL(string: "https://api.aladhan.com/v1/timings/\(dateStr)?latitude=\(lat)&longitude=\(lon)&method=\(methodId)") else {
            return
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
                return
            }

            let decoded = try JSONDecoder().decode(AlAdhanTimingsResponse.self, from: data)
            let t = decoded.data.timings
            let tz = useGPSLocation ? TimeZone.current : (TimeZone(identifier: selectedCity.timeZoneIdentifier) ?? .current)

            var cal = Calendar(identifier: .gregorian)
            cal.timeZone = tz
            let dayComps = cal.dateComponents([.year, .month, .day], from: now)

            func parseTime(_ hhmm: String) -> Date? {
                let clean = hhmm.components(separatedBy: " ").first ?? hhmm
                let parts = clean.split(separator: ":").compactMap { Int($0) }
                guard parts.count >= 2 else { return nil }
                var c = dayComps
                c.hour = parts[0]
                c.minute = parts[1]
                c.second = 0
                return cal.date(from: c)
            }

            if let fajr = parseTime(t.Fajr),
               let sunrise = parseTime(t.Sunrise),
               let dhuhr = parseTime(t.Dhuhr),
               let asr = parseTime(t.Asr),
               let maghrib = parseTime(t.Maghrib),
               let isha = parseTime(t.Isha) {
                let items: [PrayerTimeItem] = [
                    PrayerTimeItem(name: .fajr, time: fajr),
                    PrayerTimeItem(name: .sunrise, time: sunrise),
                    PrayerTimeItem(name: .dhuhr, time: dhuhr),
                    PrayerTimeItem(name: .asr, time: asr),
                    PrayerTimeItem(name: .maghrib, time: maghrib),
                    PrayerTimeItem(name: .isha, time: isha)
                ]
                cachedOnlineTimesByDay[dayKey(for: now)] = items
                lastOnlineSyncDate = now
                UserDefaults.standard.set(now, forKey: Keys.lastOnlineSync)
                syncSourceLabel = "محدّث يومياً عبر الإنترنت • \(calculationMethod.rawValue)"
                refreshTodayPrayers()
            }
        } catch {
            // Keep offline astronomical calculation seamlessly
            syncSourceLabel = "تحديث يومي تلقائي (الحساب الفلكي المحلي)"
        }
    }

    private func alAdhanMethodId(for method: CalculationMethod) -> Int {
        switch method {
        case .ummAlQura: return 4
        case .muslimWorldLeague: return 3
        case .egyptian: return 5
        case .karachi: return 1
        case .isna: return 2
        }
    }

    private func dayKey(for date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func startTimers() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                if !Calendar.current.isDate(Date(), inSameDayAs: self.lastUpdatedDay) {
                    self.refreshTodayPrayers()
                    Task { await self.syncTodayPrayersOnline() }
                } else {
                    self.updateCountdown()
                }
            }

        dayChangeObserver = NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                guard let self else { return }
                self.refreshTodayPrayers()
                Task { await self.syncTodayPrayersOnline() }
            }
    }

    private func updateCountdown() {
        let now = Date()
        if let upcomingIndex = todayPrayers.firstIndex(where: { $0.time > now }) {
            let upcoming = todayPrayers[upcomingIndex]
            nextPrayer = upcoming
            timeRemainingText = formatInterval(upcoming.time.timeIntervalSince(now))

            if upcomingIndex > 0 {
                let prev = todayPrayers[upcomingIndex - 1]
                let total = upcoming.time.timeIntervalSince(prev.time)
                let elapsed = now.timeIntervalSince(prev.time)
                nextPrayerProgress = total > 0 ? min(1.0, max(0.0, elapsed / total)) : 0
            } else {
                nextPrayerProgress = 0.5
            }
        } else {
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now) ?? now
            let tomorrowPrayers = prayers(for: tomorrow)
            if let fajr = tomorrowPrayers.first {
                nextPrayer = fajr
                timeRemainingText = formatInterval(fajr.time.timeIntervalSince(now))
                if let ishaToday = todayPrayers.last {
                    let total = fajr.time.timeIntervalSince(ishaToday.time)
                    let elapsed = now.timeIntervalSince(ishaToday.time)
                    nextPrayerProgress = total > 0 ? min(1.0, max(0.0, elapsed / total)) : 0
                }
            }
        }
    }

    private func formatInterval(_ interval: TimeInterval) -> String {
        let totalSeconds = max(0, Int(interval))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }

    private func saveCity() {
        if let data = try? JSONEncoder().encode(selectedCity) {
            UserDefaults.standard.set(data, forKey: Keys.city)
        }
    }
}

private struct AlAdhanTimingsResponse: Decodable {
    let data: AlAdhanDataDTO
}

private struct AlAdhanDataDTO: Decodable {
    let timings: AlAdhanTimingsDTO
}

private struct AlAdhanTimingsDTO: Decodable {
    let Fajr: String
    let Sunrise: String
    let Dhuhr: String
    let Asr: String
    let Maghrib: String
    let Isha: String
}
