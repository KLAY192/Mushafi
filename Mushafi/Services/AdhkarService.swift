import Foundation
import Combine

@MainActor
final class AdhkarService: ObservableObject {
    @Published private(set) var categories: [DhikrCategory] = AdhkarCatalog.allCategories
    @Published private(set) var completedCounts: [String: Int] = [:]

    private enum Keys {
        static let completedCounts = "adhkar_completed_counts"
        static let lastResetDate = "adhkar_last_reset_date"
    }

    init() {
        loadAndCheckDailyReset()
    }

    func loadAndCheckDailyReset() {
        let calendar = Calendar.current
        if let lastDate = UserDefaults.standard.object(forKey: Keys.lastResetDate) as? Date {
            if !calendar.isDateInToday(lastDate) {
                completedCounts = [:]
                saveCounts()
                UserDefaults.standard.set(Date(), forKey: Keys.lastResetDate)
                return
            }
        } else {
            UserDefaults.standard.set(Date(), forKey: Keys.lastResetDate)
        }

        if let saved = UserDefaults.standard.dictionary(forKey: Keys.completedCounts) as? [String: Int] {
            completedCounts = saved
        }
    }

    func count(for item: DhikrItem) -> Int {
        completedCounts[item.id] ?? 0
    }

    func isCompleted(_ item: DhikrItem) -> Bool {
        count(for: item) >= item.targetCount
    }

    func increment(_ item: DhikrItem) {
        let current = count(for: item)
        guard current < item.targetCount else { return }
        completedCounts[item.id] = current + 1
        saveCounts()
    }

    func resetItem(_ item: DhikrItem) {
        completedCounts[item.id] = 0
        saveCounts()
    }

    func resetCategory(_ category: DhikrCategory) {
        for item in category.items {
            completedCounts[item.id] = 0
        }
        saveCounts()
    }

    func resetAll() {
        completedCounts = [:]
        UserDefaults.standard.set(Date(), forKey: Keys.lastResetDate)
        saveCounts()
    }

    func completedRepetitions(for category: DhikrCategory) -> Int {
        category.items.reduce(0) { sum, item in
            sum + min(count(for: item), item.targetCount)
        }
    }

    func completionPercentage(for category: DhikrCategory) -> Double {
        let total = category.totalRequiredRepetitions
        guard total > 0 else { return 0 }
        let done = completedRepetitions(for: category)
        return (Double(done) / Double(total)) * 100.0
    }

    var totalRequiredRepetitions: Int {
        categories.reduce(0) { $0 + $1.totalRequiredRepetitions }
    }

    var totalCompletedRepetitions: Int {
        categories.reduce(0) { $0 + completedRepetitions(for: $1) }
    }

    var overallCompletionPercentage: Double {
        let total = totalRequiredRepetitions
        guard total > 0 else { return 0 }
        return (Double(totalCompletedRepetitions) / Double(total)) * 100.0
    }

    private func saveCounts() {
        UserDefaults.standard.set(completedCounts, forKey: Keys.completedCounts)
    }
}

enum AdhkarCatalog {
    static let allCategories: [DhikrCategory] = [
        DhikrCategory(
            id: "morning",
            title: "أذكار الصباح",
            subtitle: "تُقال من بعد صلاة الفجر حتى طلوع الشمس",
            iconName: "sunrise.fill",
            items: [
                DhikrItem(
                    id: "m_kursi",
                    text: "اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.",
                    targetCount: 1,
                    reference: "سورة البقرة: 255",
                    virtue: "من قالها حين يصبح أُجير من الجن حتى يمسي."
                ),
                DhikrItem(
                    id: "m_ikhlas",
                    text: "قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ.",
                    targetCount: 3,
                    reference: "سورة الإخلاص",
                    virtue: "تكفيك من كل شيء مع المعوذتين."
                ),
                DhikrItem(
                    id: "m_falaq",
                    text: "قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ.",
                    targetCount: 3,
                    reference: "سورة الفلق",
                    virtue: "حفظ من كل شر وحسد."
                ),
                DhikrItem(
                    id: "m_nas",
                    text: "قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ.",
                    targetCount: 3,
                    reference: "سورة الناس",
                    virtue: "تعويذ وحفظ من الوسواس."
                ),
                DhikrItem(
                    id: "m_asbahna",
                    text: "أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ.",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "سؤال الله خير اليوم وبركته."
                ),
                DhikrItem(
                    id: "m_sayyid",
                    text: "اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.",
                    targetCount: 1,
                    reference: "سيد الاستغفار - البخاري",
                    virtue: "من قالها موقناً بها فمات من يومه دخل الجنة."
                ),
                DhikrItem(
                    id: "m_bismillah",
                    text: "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.",
                    targetCount: 3,
                    reference: "أبو داود والترمذي",
                    virtue: "لم يضره شيء بإذن الله."
                ),
                DhikrItem(
                    id: "m_raditu",
                    text: "رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا.",
                    targetCount: 3,
                    reference: "أحمد وأبو داود",
                    virtue: "كان حقاً على الله أن يرضيه يوم القيامة."
                ),
                DhikrItem(
                    id: "m_subhan",
                    text: "سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.",
                    targetCount: 100,
                    reference: "متفق عليه",
                    virtue: "حُطت خطاياه وإن كانت مثل زبد البحر."
                )
            ]
        ),
        DhikrCategory(
            id: "evening",
            title: "أذكار المساء",
            subtitle: "تُقال من بعد صلاة العصر حتى الغروب",
            iconName: "sunset.fill",
            items: [
                DhikrItem(
                    id: "e_kursi",
                    text: "اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَن ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.",
                    targetCount: 1,
                    reference: "سورة البقرة: 255",
                    virtue: "حفظ من الشياطين حتى الصباح."
                ),
                DhikrItem(
                    id: "e_ikhlas",
                    text: "قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ.",
                    targetCount: 3,
                    reference: "سورة الإخلاص",
                    virtue: "تكفيك من كل شيء."
                ),
                DhikrItem(
                    id: "e_falaq",
                    text: "قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِن شَرِّ مَا خَلَقَ ۝ وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ.",
                    targetCount: 3,
                    reference: "سورة الفلق",
                    virtue: "حرز من الشرور ليلاً."
                ),
                DhikrItem(
                    id: "e_nas",
                    text: "قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ.",
                    targetCount: 3,
                    reference: "سورة الناس",
                    virtue: "استعاذة بالله رب الناس."
                ),
                DhikrItem(
                    id: "e_amsayna",
                    text: "أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا.",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "دعاء ببركة الليل والحفظ."
                ),
                DhikrItem(
                    id: "e_kalimat",
                    text: "أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ.",
                    targetCount: 3,
                    reference: "رواه مسلم",
                    virtue: "حفظ من الهوام والشرور."
                ),
                DhikrItem(
                    id: "e_bismillah",
                    text: "بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.",
                    targetCount: 3,
                    reference: "أبو داود والترمذي",
                    virtue: "وقاية تامة بإذن الله."
                )
            ]
        ),
        DhikrCategory(
            id: "after_prayer",
            title: "أذكار بعد الصلاة",
            subtitle: "الأذكار المسنونة بعد السلام من الفريضة",
            iconName: "hands.sparkles.fill",
            items: [
                DhikrItem(
                    id: "ap_astaghfir",
                    text: "أَسْتَغْفِرُ اللَّهَ (ثلاثاً) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ.",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "سنة نبوية ثابتة بعد كل سلام."
                ),
                DhikrItem(
                    id: "ap_subhan",
                    text: "سُبْحَانَ اللَّهِ.",
                    targetCount: 33,
                    reference: "رواه مسلم",
                    virtue: "تغفر خطاياه وإن كانت مثل زبد البحر."
                ),
                DhikrItem(
                    id: "ap_hamd",
                    text: "الْحَمْدُ لِلَّهِ.",
                    targetCount: 33,
                    reference: "رواه مسلم",
                    virtue: "تملأ الميزان."
                ),
                DhikrItem(
                    id: "ap_akbar",
                    text: "اللَّهُ أَكْبَرُ.",
                    targetCount: 33,
                    reference: "رواه مسلم",
                    virtue: "تمام التسبيح بعد الصلاة."
                ),
                DhikrItem(
                    id: "ap_tawhid",
                    text: "لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "تمام المئة بعد الثلاث وثلاثين."
                ),
                DhikrItem(
                    id: "ap_kursi",
                    text: "قراءة آية الكرسي دبر كل صلاة مكتوبة.",
                    targetCount: 1,
                    reference: "النسائي",
                    virtue: "لم يمنعه من دخول الجنة إلا أن يموت."
                )
            ]
        ),
        DhikrCategory(
            id: "sleep",
            title: "أذكار النوم",
            subtitle: "قبل النوم على طهارة",
            iconName: "moon.zzz.fill",
            items: [
                DhikrItem(
                    id: "s_bismika",
                    text: "بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، فَإِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ.",
                    targetCount: 1,
                    reference: "متفق عليه",
                    virtue: "حفظ النفس عند النوم."
                ),
                DhikrItem(
                    id: "s_allahumma",
                    text: "اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ.",
                    targetCount: 3,
                    reference: "أبو داود والترمذي",
                    virtue: "دعاء عند وضع اليد تحت الخد."
                ),
                DhikrItem(
                    id: "s_tasbeeh",
                    text: "سُبْحَانَ اللَّهِ (33)، الْحَمْدُ لِلَّهِ (33)، اللَّهُ أَكْبَرُ (34).",
                    targetCount: 1,
                    reference: "متفق عليه",
                    virtue: "خير من خادم كما أوصى النبي ﷺ فاطمة."
                )
            ]
        ),
        DhikrCategory(
            id: "waking",
            title: "أذكار الاستيقاظ",
            subtitle: "عند الاستيقاظ من النوم",
            iconName: "sun.max.fill",
            items: [
                DhikrItem(
                    id: "w_hamd",
                    text: "الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ.",
                    targetCount: 1,
                    reference: "رواه البخاري",
                    virtue: "شكر الله على نعمة الحياة كل صباح."
                ),
                DhikrItem(
                    id: "w_afani",
                    text: "الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ.",
                    targetCount: 1,
                    reference: "الترمذي",
                    virtue: "استحضار نعمة العافية."
                )
            ]
        ),
        DhikrCategory(
            id: "mosque_home",
            title: "أذكار المسجد والمنزل",
            subtitle: "الدخول والخروج من المسجد والبيت",
            iconName: "building.columns.fill",
            items: [
                DhikrItem(
                    id: "mh_enter",
                    text: "اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ (عند دخول المسجد).",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "طلب الرحمة عند دخول بيت الله."
                ),
                DhikrItem(
                    id: "mh_exit",
                    text: "اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ (عند الخروج من المسجد).",
                    targetCount: 1,
                    reference: "رواه مسلم",
                    virtue: "طلب الرزق والفضل بعد الصلاة."
                ),
                DhikrItem(
                    id: "mh_home_exit",
                    text: "بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ (عند الخروج من المنزل).",
                    targetCount: 1,
                    reference: "أبو داود والترمذي",
                    virtue: "يُقال له: هُديت وكُفيت ووُقيت."
                )
            ]
        ),
        DhikrCategory(
            id: "tasbeeh",
            title: "التسبيح والاستغفار",
            subtitle: "أذكار مطلقة في كل وقت",
            iconName: "sparkles",
            items: [
                DhikrItem(
                    id: "t_istighfar",
                    text: "أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ.",
                    targetCount: 100,
                    reference: "متفق عليه",
                    virtue: "كان النبي ﷺ يستغفر في اليوم أكثر من سبعين مرة."
                ),
                DhikrItem(
                    id: "t_salawat",
                    text: "اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ.",
                    targetCount: 10,
                    reference: "رواه مسلم",
                    virtue: "من صلى عليّ واحدة صلى الله عليه عشراً."
                ),
                DhikrItem(
                    id: "t_hawqala",
                    text: "لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ.",
                    targetCount: 33,
                    reference: "متفق عليه",
                    virtue: "كنز من كنوز الجنة."
                )
            ]
        )
    ]
}
