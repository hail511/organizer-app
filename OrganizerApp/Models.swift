import Foundation

struct FoodLog: Identifiable, Codable {
    var id = UUID()
    var amount: Double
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
}

struct FixedExpense: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var dueDay: Int
}

struct PlannedCost: Identifiable, Codable {
    var id = UUID()
    var name: String
    var amount: Double
    var date: Date
}

enum SubStatus: String, Codable, CaseIterable {
    case active = "نشط"
    case cancelled = "ملغي"
    case paused = "موقوف"
}

struct Subscription: Identifiable, Codable {
    var id = UUID()
    var name: String
    var price: Double
    var renewalDate: Date
    var status: SubStatus
}

struct TaskItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var dueDate: Date
    var done: Bool
}

struct AppData: Codable {
    var income: Double = 0
    var incomeDay: Int = 1
    var foodLimit: Double = 0
    var foodLogs: [FoodLog] = []
    var schedule: [ScheduleEntry] = []
    var fixedExpenses: [FixedExpense] = []
    var plannedCosts: [PlannedCost] = []
    var subscriptions: [Subscription] = []
    var tasks: [TaskItem] = []
}

final class Store: ObservableObject {
    @Published var data: AppData {
        didSet { save() }
    }
    private let key = "organizer-data-v1"

    init() {
        if let raw = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            data = decoded
        } else {
            data = AppData()
        }
    }

    private func save() {
        if let raw = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(raw, forKey: key)
        }
    }

    var todayFood: Double {
        let cal = Calendar.current
        return data.foodLogs.filter { cal.isDateInToday($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var weekFood: Double {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .weekOfYear, for: Date()) else { return 0 }
        return data.foodLogs.filter { interval.contains($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var monthFood: Double {
        let cal = Calendar.current
        guard let interval = cal.dateInterval(of: .month, for: Date()) else { return 0 }
        return data.foodLogs.filter { interval.contains($0.date) }.reduce(0) { $0 + $1.amount }
    }
    var fixedTotal: Double { data.fixedExpenses.reduce(0) { $0 + $1.amount } }
    var plannedTotal: Double { data.plannedCosts.reduce(0) { $0 + $1.amount } }
    var subsTotal: Double {
        data.subscriptions.filter { $0.status == .active }.reduce(0) { $0 + $1.price }
    }
    var leftover: Double { data.income - fixedTotal - plannedTotal - subsTotal }

    var nextIncomeDate: Date? {
        guard data.income > 0 else { return nil }
        let cal = Calendar.current
        let now = Date()
        var comps = cal.dateComponents([.year, .month], from: now)
        comps.day = min(max(data.incomeDay, 1), 28)
        guard var candidate = cal.date(from: comps) else { return nil }
        if candidate < cal.startOfDay(for: now) {
            candidate = cal.date(byAdding: .month, value: 1, to: candidate) ?? candidate
        }
        return candidate
    }
}

func sar(_ v: Double) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    f.maximumFractionDigits = v.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
    return (f.string(from: NSNumber(value: v)) ?? "\(v)") + " ر.س"
}

let weekdayNames = ["", "الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
