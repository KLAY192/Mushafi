import Foundation

enum NotificationSoundMode: String, CaseIterable, Identifiable, Codable {
    case sheikhAdhan = "صوت أذان شيخ"
    case standard = "صوت إشعار عادي"
    case silent = "صامت"

    var id: String { rawValue }
}

enum SheikhAdhanVoice: String, CaseIterable, Identifiable, Codable {
    case alafasy = "الشيخ مشاري العفاسي"
    case aliMulla = "الشيخ علي الملا (الحرم المكي)"
    case alqatami = "الشيخ ناصر القطامي"
    case abdulbasit = "الشيخ عبدالباسط عبدالصمد"

    var id: String { rawValue }

    var fileName: String {
        switch self {
        case .alafasy: return "adhan_alafasy.wav"
        case .aliMulla: return "adhan_alimulla.wav"
        case .alqatami: return "adhan_alqatami.wav"
        case .abdulbasit: return "adhan_abdulbasit.wav"
        }
    }

    var shortDescription: String {
        switch self {
        case .alafasy: return "أذان عذب وهادئ"
        case .aliMulla: return "أذان المسجد الحرام"
        case .alqatami: return "أذان خاشع"
        case .abdulbasit: return "أذان كلاسيكي"
        }
    }
}

enum IslamicTipsCatalog {
    static let tips: [String] = [
        "نصيحة: حافظ على ركعتي الفجر فهما خير من الدنيا وما فيها.",
        "نصيحة: الدعاء بين الأذان والإقامة لا يُرد، اغتنم هذه اللحظات.",
        "نصيحة: قراءة آية الكرسي دبر كل صلاة مكتوبة سبب لدخول الجنة.",
        "نصيحة: أكثر من قول (لا حول ولا قوة إلا بالله) فإنها كنز من كنوز الجنة.",
        "نصيحة: اجعل لك ورداً يومياً من القرآن الكريم ولو صفحة واحدة من مصحف المدينة.",
        "نصيحة: سبحان الله وبحمده مئة مرة في الصباح والمساء تحط الخطايا وإن كانت مثل زبد البحر.",
        "نصيحة: تبسّمك في وجه أخيك صدقة، وابدأ يومك بكلمة طيبة.",
        "نصيحة: أسبغ الوضوء على المكاره، فإنه يرفع الدرجات ويمحو الخطايا.",
        "نصيحة: صلاة الضحى صدقة عن كل مفاصل جسمك، ولو ركعتين.",
        "نصيحة: الاستغفار يفتح الأقفال ويجلب الرزق والسكينة للقلب.",
        "نصيحة: صلِّ على النبي ﷺ عشراً حين تصبح وعشراً حين تمسي لتنال شفاعته.",
        "نصيحة: ردد مع المؤذن مثل ما يقول ثم صلِّ على النبي ﷺ وسل الله له الوسيلة."
    ]

    static func tip(forIndex index: Int) -> String {
        tips[abs(index) % tips.count]
    }
}
