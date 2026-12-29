import Foundation

struct FoodLog: Identifiable, Codable {
    var id = UUID()
    var amount: Double
    var note: String
    var date: Date
}

enum ExpenseCategory: String, Codable, CaseIterable {
    case food = "أكل"
    case car = "سيارة"
    case fuel = "بنزين"
    case supermarket = "سوبر ماركت"
    case coffee = "قهوة"
    case shopping = "تسوق"
    case bills = "فواتير"
    case health = "صحة"
    case other = "أخرى"
    var icon: String {
        switch self {
        case .food: return "fork.knife"
        case .car: return "car.fill"
        case .fuel: return "fuelpump.fill"
        case .supermarket: return "cart.fill"
        case .coffee: return "cup.and.saucer.fill"
        case .shopping: return "bag.fill"
        case .bills: return "doc.text.fill"
        case .health: return "cross.case.fill"
        case .other: return "tag.fill"
        }
    }
}

struct PersonalExpense: Identifiable, Codable {
    var id = UUID()
    var amount: Double
    var category: ExpenseCategory
    var note: String
    var date: Date
}

struct ScheduleEntry: Identifiable, Codable {
    var id = UUID()
    var title: String
    var weekday: Int // 1 = الأحد ... 7 = السبت
    var startTime: Date
    var endTime: Date
    var building: String
    var room: String
    var differentBuilding: Bool
    var usualBuilding: String? = nil
}

struct FixedExpense: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var dueDay: Int?
}

struct PlannedCost: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var date: Date
    var note: String? = nil
}

enum SubStatus: String, Codable, CaseIterable {
    case active = "نشط"
    case paused = "موقوف"
    case cancelled = "ملغي"
}

enum SubCycle: String, Codable, CaseIterable {
    case monthly = "شهري"
    case yearly = "سنوي"
}

struct Subscription: Identifiable, Codable {
    var id = UUID()
    var name: String
    var price: Double
    var renewalDate: Date
    var status: SubStatus
    var cycle: SubCycle? = nil
    var effectiveCycle: SubCycle { cycle ?? .monthly }
    var monthlyEquivalent: Double { effectiveCycle == .yearly ? price / 12 : price }
}

struct TaskItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var dueDate: Date?
    var done: Bool
    var note: String? = nil
}

struct AppData: Codable {
    var income: Double? = nil
    var incomeDay: Int? = nil
    var foodLimit: Double? = nil
    var foodLogs: [FoodLog] = []
    var schedule: [ScheduleEntry] = []
    var fixedExpenses: [FixedExpense] = []
    var plannedCosts: [PlannedCost] = []
    var subscriptions: [Subscription] = []
    var tasks: [TaskItem] = []
    var personalExpenses: [PersonalExpense] = []

    init() {}
    enum CodingKeys: String, CodingKey {
        case income, incomeDay, foodLimit, foodLogs, schedule, fixedExpenses, plannedCosts, subscriptions, tasks, personalExpenses
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        income = try c.decodeIfPresent(Double.self, forKey: .income)
        incomeDay = try c.decodeIfPresent(Int.self, forKey: .incomeDay)
        foodLimit = try c.decodeIfPresent(Double.self, forKey: .foodLimit)
        foodLogs = try c.decodeIfPresent([FoodLog].self, forKey: .foodLogs) ?? []
        schedule = try c.decodeIfPresent([ScheduleEntry].self, forKey: .schedule) ?? []
        fixedExpenses = try c.decodeIfPresent([FixedExpense].self, forKey: .fixedExpenses) ?? []
        plannedCosts = try c.decodeIfPresent([PlannedCost].self, forKey: .plannedCosts) ?? []
        subscriptions = try c.decodeIfPresent([Subscription].self, forKey: .subscriptions) ?? []
        tasks = try c.decodeIfPresent([TaskItem].self, forKey: .tasks) ?? []
        personalExpenses = try c.decodeIfPresent([PersonalExpense].self, forKey: .personalExpenses) ?? []
        // نسخة 1.0 كانت تحفظ الصفر مكان «غير مُدخل»
        if income == 0 { income = nil }
        if foodLimit == 0 { foodLimit = nil }
    }
}

final class Store: ObservableObject {
    @Published var data: AppData { didSet { save() } }
    private let key = "organizer-data-v1"
    init() {
        if let raw = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            data = decoded
        } else { data = AppData() }
    }
    private func save() {
        if let raw = try? JSONEncoder().encode(data) { UserDefaults.standard.set(raw, forKey: key) }
    }
    var todayFood: Double {
        data.foodLogs.filter { Calendar.current.isDateInToday($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var weekFood: Double {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let offset = cal.component(.weekday, from: today) - 1 // الأحد بداية الأسبوع
        guard let start = cal.date(byAdding: .day, value: -offset, to: today),
              let end = cal.date(byAdding: .day, value: 7, to: start) else { return 0 }
        return data.foodLogs.filter { $0.date >= start && $0.date < end }.reduce(0) { $0 + $1.amount }
    }
    var monthFood: Double {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .month, for: Date()) else { return 0 }
        return data.foodLogs.filter { interval.contains($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var todayExpenses: Double {
        data.personalExpenses.filter { Calendar.current.isDateInToday($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var weekExpenses: Double {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let offset = cal.component(.weekday, from: today) - 1
        guard let start = cal.date(byAdding: .day, value: -offset, to: today),
              let end = cal.date(byAdding: .day, value: 7, to: start) else { return 0 }
        return data.personalExpenses.filter { $0.date >= start && $0.date < end }.reduce(0) { $0 + $1.amount }
    }
    var monthExpenses: Double {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .month, for: Date()) else { return 0 }
        return data.personalExpenses.filter { interval.contains($0.date) }.reduce(0) { $0 + $1.amount }
    }
    func monthExpenses(for category: ExpenseCategory) -> Double {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .month, for: Date()) else { return 0 }
        return data.personalExpenses.filter { $0.category == category && interval.contains($0.date) }
            .reduce(0) { $0 + $1.amount }
    }
    var fixedTotal: Double { data.fixedExpenses.reduce(0) { $0 + $1.amount } }
    var upcomingPlannedTotal: Double {
        let start = Calendar.current.startOfDay(for: Date())
        return data.plannedCosts.filter { $0.date >= start }.reduce(0) { $0 + $1.amount }
    }
    var activeSubs: [Subscription] { data.subscriptions.filter { $0.status == .active } }
    var subsMonthlyTotal: Double { activeSubs.reduce(0) { $0 + $1.monthlyEquivalent } }
    var leftover: Double { (data.income ?? 0) - fixedTotal - subsMonthlyTotal - upcomingPlannedTotal }
    var nextIncomeDate: Date? {
        guard let day = data.incomeDay else { return nil }
        return nextDate(dayOfMonth: day)
    }
}

func clampedDate(year: Int, month: Int, day: Int) -> Date? {
    let cal = Calendar.current
    var comps = DateComponents(); comps.year = year; comps.month = month; comps.day = 1
    guard let first = cal.date(from: comps),
          let range = cal.range(of: .day, in: .month, for: first) else { return nil }
    comps.day = min(max(day, 1), range.count)
    return cal.date(from: comps)
}

func nextDate(dayOfMonth day: Int, from now: Date = Date()) -> Date {
    let cal = Calendar.current
    let y = cal.component(.year, from: now), m = cal.component(.month, from: now)
    let candidate = clampedDate(year: y, month: m, day: day) ?? now
    if candidate >= cal.startOfDay(for: now) { return candidate }
    let next = cal.date(byAdding: .month, value: 1, to: cal.startOfDay(for: now)) ?? now
    return clampedDate(year: cal.component(.year, from: next), month: cal.component(.month, from: next), day: day) ?? next
}

func sar(_ v: Double) -> String {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.numberStyle = .decimal
    f.maximumFractionDigits = v.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
    return (f.string(from: NSNumber(value: v)) ?? "\(v)") + " ر.س"
}

func relativeDayLabel(_ date: Date) -> String {
    let cal = Calendar.current
    let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: cal.startOfDay(for: date)).day ?? 0
    switch days {
    case 0: return "اليوم"
    case 1: return "بكره"
    case 2: return "بعد بكره"
    case -1: return "أمس"
    default:
        if days > 0 { return "بعد \(days) يوم" }
        return "من \(abs(days)) يوم"
    }
}

let weekdayNames = ["", "الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
