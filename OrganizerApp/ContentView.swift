import SwiftUI

// MARK: - الألوان
struct Palette {
    let bg: Color, primary: Color, text: Color, muted: Color, border: Color, card: Color
    let amber: Color, amberBg: Color, red: Color, green: Color
    init(_ scheme: ColorScheme) {
        if scheme == .dark {
            bg = Color(red: 0.051, green: 0.082, blue: 0.071)          // #0d1512
            primary = Color(red: 0.180, green: 0.659, blue: 0.561)     // #2ea88f
            text = Color(red: 0.910, green: 0.945, blue: 0.929)
            muted = Color(red: 0.604, green: 0.678, blue: 0.639)
            border = Color(red: 0.165, green: 0.231, blue: 0.204)
            card = Color(red: 0.086, green: 0.133, blue: 0.118)
            amber = Color(red: 0.961, green: 0.761, blue: 0.306)
            amberBg = Color(red: 0.961, green: 0.761, blue: 0.306).opacity(0.16)
            red = Color(red: 0.973, green: 0.443, blue: 0.443)
            green = Color(red: 0.180, green: 0.659, blue: 0.561)
        } else {
            bg = Color(red: 0.949, green: 0.965, blue: 0.953)          // #F2F6F3
            primary = Color(red: 0.055, green: 0.373, blue: 0.337)     // #0E5F56
            text = Color(red: 0.082, green: 0.129, blue: 0.114)        // #15211D
            muted = Color(red: 0.392, green: 0.451, blue: 0.424)       // #64736C
            border = Color(red: 0.863, green: 0.898, blue: 0.875)      // #dce5df
            card = .white
            amber = Color(red: 0.706, green: 0.447, blue: 0.024)
            amberBg = Color(red: 0.996, green: 0.953, blue: 0.780)
            red = Color(red: 0.863, green: 0.149, blue: 0.149)
            green = Color(red: 0.055, green: 0.373, blue: 0.337)
        }
    }
}

extension View {
    func cardStyle(_ p: Palette) -> some View {
        self.padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(p.card)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.border, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
}

enum SheetKind: Identifiable {
    case settings
    case food(FoodLog?)
    case schedule(ScheduleEntry?)
    case fixed(FixedExpense?)
    case planned(PlannedCost?)
    case sub(Subscription?)
    case task(TaskItem?)
    case expense(PersonalExpense?)
    var id: String {
        switch self {
        case .settings: return "settings"
        case .food(let x): return "food-\(x?.id.uuidString ?? "new")"
        case .schedule(let x): return "sched-\(x?.id.uuidString ?? "new")"
        case .fixed(let x): return "fixed-\(x?.id.uuidString ?? "new")"
        case .planned(let x): return "planned-\(x?.id.uuidString ?? "new")"
        case .sub(let x): return "sub-\(x?.id.uuidString ?? "new")"
        case .task(let x): return "task-\(x?.id.uuidString ?? "new")"
        case .expense(let x): return "expense-\(x?.id.uuidString ?? "new")"
        }
    }
}

struct ContentView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var tab = 0
    @State private var sheet: SheetKind? = nil
    private let tabs: [(String, String)] = [
        ("اليوم", "sun.max.fill"),
        ("الجدول", "calendar"),
        ("الفلوس", "wallet.pass.fill"),
        ("المصاريف", "chart.pie.fill"),
        ("الاشتراكات", "arrow.triangle.2.circlepath"),
        ("المهام", "list.bullet")
    ]
    var body: some View {
        let p = Palette(scheme)
        ZStack(alignment: .bottom) {
            p.bg.ignoresSafeArea()
            Group {
                switch tab {
                case 0: TodayView(sheet: $sheet)
                case 1: ScheduleView(sheet: $sheet)
                case 2: MoneyView(sheet: $sheet)
                case 3: ExpensesView(sheet: $sheet)
                case 4: SubsView(sheet: $sheet)
                default: TasksView(sheet: $sheet)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack(spacing: 2) {
                ForEach(0..<tabs.count, id: \.self) { i in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) { tab = i }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: tabs[i].1).font(.system(size: 18, weight: .semibold))
                            Text(tabs[i].0).font(.caption2.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .padding(.vertical, 6)
                        .foregroundColor(tab == i ? .white : p.muted)
                        .background(Capsule().fill(tab == i ? p.primary : Color.clear))
                    }
                    .accessibilityLabel(tabs[i].0)
                }
            }
            .padding(6)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(p.border, lineWidth: 1))
            .shadow(color: .black.opacity(0.16), radius: 16, y: 6)
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .foregroundColor(p.text)
        .sheet(item: $sheet) { kind in
            switch kind {
            case .settings: SettingsForm()
            case .food(let x): FoodForm(existing: x)
            case .schedule(let x): ScheduleForm(existing: x)
            case .fixed(let x): FixedForm(existing: x)
            case .planned(let x): PlannedForm(existing: x)
            case .sub(let x): SubForm(existing: x)
            case .task(let x): TaskForm(existing: x)
            case .expense(let x): ExpenseForm(existing: x)
            }
        }
    }
}

func pageTitle(_ title: String, _ subtitle: String?, _ p: Palette) -> some View {
    VStack(alignment: .leading, spacing: 2) {
        Text(title).font(.largeTitle.bold()).foregroundColor(p.text)
        if let subtitle { Text(subtitle).font(.subheadline).foregroundColor(p.muted) }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
}

func sectionHeader(_ title: String, actionTitle: String?, _ p: Palette, action: (() -> Void)?) -> some View {
    HStack {
        Text(title).font(.headline).foregroundColor(p.text)
        Spacer()
        if let actionTitle, let action {
            Button(actionTitle, action: action)
                .font(.subheadline.weight(.semibold)).foregroundColor(p.primary)
                .frame(minHeight: 44)
        }
    }
}

func emptyText(_ text: String, _ p: Palette) -> some View {
    Text(text).font(.subheadline).foregroundColor(p.muted)
        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 4)
}

func dateString(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ar_SA")
    f.dateFormat = "EEEE d MMMM yyyy"
    return f.string(from: date)
}
func shortDate(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ar_SA")
    f.dateFormat = "d MMMM"
    return f.string(from: date)
}
func timeString(_ date: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "ar_SA")
    f.dateFormat = "h:mm a"
    return f.string(from: date)
}

// MARK: - اليوم
struct UpcomingItem: Identifiable {
    let id = UUID()
    let title: String
    let date: Date
    let detail: String
}

struct TodayView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    var body: some View {
        let p = Palette(scheme)
        let limit = store.data.foodLimit ?? 0
        let spent = store.todayFood
        let over = limit > 0 && spent > limit
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("يومك", dateString(Date()), p)

                // بطاقة الأكل الكبيرة
                VStack(alignment: .leading, spacing: 10) {
                    Text("مصروف الأكل اليوم").font(.headline).foregroundColor(.white.opacity(0.9))
                    if limit > 0 {
                        Text("\(sar(spent)) من \(sar(limit))").font(.title.bold()).foregroundColor(.white)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.25))
                                Capsule().fill(over ? p.red : Color.white)
                                    .frame(width: geo.size.width * min(spent / limit, 1))
                            }
                        }.frame(height: 10)
                        Text(over ? "تجاوزت الحد بـ \(sar(spent - limit))" : "باقي لك \(sar(limit - spent))")
                            .font(.subheadline.weight(.semibold)).foregroundColor(over ? Color(red: 1, green: 0.75, blue: 0.7) : .white)
                    } else {
                        Text(sar(spent)).font(.title.bold()).foregroundColor(.white)
                        Text("ما حددت حدًا يوميًا بعد").font(.subheadline).foregroundColor(.white.opacity(0.85))
                    }
                    HStack(spacing: 10) {
                        Button { sheet = .food(nil) } label: {
                            Text("سجّل مصروف أكل").font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Color.white).foregroundColor(p.primary)
                                .clipShape(Capsule())
                        }
                        Button { sheet = .settings } label: {
                            Text(limit > 0 ? "تعديل الحد" : "حدّد الحد").font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Color.white.opacity(0.18)).foregroundColor(.white)
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(p.primary)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: p.primary.opacity(0.3), radius: 10, y: 4)

                // مجاميع
                HStack(spacing: 10) {
                    totalCard("اليوم", store.todayFood, p)
                    totalCard("الأسبوع", store.weekFood, p)
                    totalCard("الشهر", store.monthFood, p)
                }

                // أكل اليوم
                let todays = store.data.foodLogs.filter { Calendar.current.isDateInToday($0.date) }
                    .sorted { $0.date > $1.date }
                if !todays.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        sectionHeader("أكل اليوم", actionTitle: nil, p, action: nil)
                        ForEach(todays) { log in
                            Button { sheet = .food(log) } label: {
                                HStack {
                                    Text(log.note.isEmpty ? "مصروف أكل" : log.note).foregroundColor(p.text)
                                    Spacer()
                                    Text(sar(log.amount)).font(.body.weight(.semibold)).foregroundColor(p.text)
                                }.frame(minHeight: 44)
                            }
                            if log.id != todays.last?.id { Divider().background(p.border) }
                        }
                    }.cardStyle(p)
                }

                // كمّل بياناتك
                let missing = missingItems()
                if !missing.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("كمّل بياناتك").font(.headline).foregroundColor(p.text)
                        ForEach(missing, id: \.self) { item in
                            HStack(spacing: 8) {
                                Image(systemName: "circle").foregroundColor(p.amber)
                                Text(item).foregroundColor(p.text)
                            }.frame(minHeight: 32)
                        }
                        Button { sheet = .settings } label: {
                            Text("أدخل بياناتك").font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(p.primary).foregroundColor(.white).clipShape(Capsule())
                        }
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(p.amberBg).clipShape(RoundedRectangle(cornerRadius: 18))
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.amber.opacity(0.4), lineWidth: 1))
                }

                // عندك اليوم
                let todayWeekday = Calendar.current.component(.weekday, from: Date())
                let classes = store.data.schedule.filter { $0.weekday == todayWeekday }
                    .sorted { $0.startTime < $1.startTime }
                let dueTasks = store.data.tasks.filter { t in
                    guard !t.done, let d = t.dueDate else { return false }
                    return Calendar.current.startOfDay(for: d) <= Calendar.current.startOfDay(for: Date())
                }.sorted { ($0.dueDate ?? Date()) < ($1.dueDate ?? Date()) }
                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("عندك اليوم", actionTitle: nil, p, action: nil)
                    if classes.isEmpty && dueTasks.isEmpty {
                        emptyText("ما عندك حصص ولا مهام مستحقة اليوم", p)
                    }
                    ForEach(classes) { entry in
                        Button { sheet = .schedule(entry) } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "calendar").foregroundColor(p.primary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title).foregroundColor(p.text).font(.body.weight(.semibold))
                                    Text("\(timeString(entry.startTime)) – \(timeString(entry.endTime))")
                                        .font(.caption).foregroundColor(p.muted)
                                }
                                Spacer()
                            }.frame(minHeight: 44)
                        }
                    }
                    ForEach(dueTasks) { task in
                        HStack(spacing: 10) {
                            Button { toggleTask(task) } label: {
                                Image(systemName: "circle").font(.title3).foregroundColor(p.primary)
                                    .frame(width: 44, height: 44)
                            }.accessibilityLabel("إنجاز \(task.title)")
                            VStack(alignment: .leading, spacing: 2) {
                                Text(task.title).foregroundColor(p.text)
                                if let d = task.dueDate {
                                    Text(relativeDayLabel(d)).font(.caption)
                                        .foregroundColor(Calendar.current.isDateInToday(d) ? p.muted : p.red)
                                }
                            }
                            Spacer()
                        }
                    }
                }.cardStyle(p)

                // القادم قريبًا + الدخل
                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("القادم قريبًا", actionTitle: nil, p, action: nil)
                    let items = upcomingItems()
                    if items.isEmpty { emptyText("ما فيه شيء قريب", p) }
                    ForEach(items) { item in
                        HStack(spacing: 10) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(item.title).foregroundColor(p.text).font(.body.weight(.semibold))
                                Text(item.detail).font(.caption).foregroundColor(p.muted)
                            }
                            Spacer()
                            Text(relativeDayLabel(item.date)).font(.subheadline.weight(.semibold))
                                .foregroundColor(item.date < Calendar.current.startOfDay(for: Date()) ? p.red : p.primary)
                        }.frame(minHeight: 44)
                        if item.id != items.last?.id { Divider().background(p.border) }
                    }
                    if let incomeDate = store.nextIncomeDate, let income = store.data.income {
                        Divider().background(p.border)
                        HStack(spacing: 10) {
                            Image(systemName: "arrow.down.circle.fill").foregroundColor(p.green)
                            Text("الدخل القادم \(sar(income))").foregroundColor(p.text).font(.body.weight(.semibold))
                            Spacer()
                            Text("\(relativeDayLabel(incomeDate)) · \(shortDate(incomeDate))")
                                .font(.subheadline).foregroundColor(p.muted)
                        }.frame(minHeight: 44)
                    }
                }.cardStyle(p)
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func totalCard(_ title: String, _ value: Double, _ p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption.weight(.semibold)).foregroundColor(p.muted)
            Text(sar(value)).font(.headline).foregroundColor(p.text)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(p.card).clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.border, lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
    func missingItems() -> [String] {
        var items: [String] = []
        if store.data.income == nil { items.append("الدخل الشهري") }
        if store.data.incomeDay == nil { items.append("يوم نزول الدخل") }
        if store.data.foodLimit == nil { items.append("حد مصروف الأكل اليومي") }
        return items
    }
    func toggleTask(_ task: TaskItem) {
        if let i = store.data.tasks.firstIndex(where: { $0.id == task.id }) {
            store.data.tasks[i].done.toggle()
        }
    }
    func upcomingItems() -> [UpcomingItem] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        guard let from = cal.date(byAdding: .day, value: -30, to: today),
              let to = cal.date(byAdding: .day, value: 45, to: today) else { return [] }
        var items: [UpcomingItem] = []
        for f in store.data.fixedExpenses {
            if let day = f.dueDay {
                items.append(UpcomingItem(title: f.name, date: nextDate(dayOfMonth: day), detail: "مصروف ثابت · \(sar(f.amount))"))
            }
        }
        for c in store.data.plannedCosts {
            items.append(UpcomingItem(title: c.name, date: c.date, detail: "تكلفة مخططة · \(sar(c.amount))"))
        }
        for s in store.activeSubs {
            items.append(UpcomingItem(title: s.name, date: s.renewalDate, detail: "تجديد اشتراك · \(sar(s.price))"))
        }
        for t in store.data.tasks where !t.done {
            if let d = t.dueDate { items.append(UpcomingItem(title: t.title, date: d, detail: "مهمة")) }
        }
        return items.filter { $0.date >= from && $0.date <= to }
            .sorted { $0.date < $1.date }
            .prefix(6).map { $0 }
    }
}

// MARK: - الجدول
struct ScheduleView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    var body: some View {
        let p = Palette(scheme)
        let todayWeekday = Calendar.current.component(.weekday, from: Date())
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    pageTitle("الجدول", "حصصك الأسبوعية", p)
                    Button { sheet = .schedule(nil) } label: {
                        Image(systemName: "plus").font(.headline)
                            .frame(width: 44, height: 44)
                            .background(p.primary).foregroundColor(.white).clipShape(Circle())
                    }.accessibilityLabel("إضافة حصة")
                }
                ForEach(1...7, id: \.self) { day in
                    let entries = store.data.schedule.filter { $0.weekday == day }
                        .sorted { $0.startTime < $1.startTime }
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Text(weekdayNames[day]).font(.headline).foregroundColor(p.text)
                            if day == todayWeekday {
                                Text("اليوم").font(.caption.weight(.bold))
                                    .padding(.horizontal, 8).padding(.vertical, 3)
                                    .background(p.primary).foregroundColor(.white).clipShape(Capsule())
                            }
                            Spacer()
                        }
                        if entries.isEmpty {
                            emptyText("لا حصص", p)
                        }
                        ForEach(entries) { entry in
                            Button { sheet = .schedule(entry) } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(entry.title).font(.body.weight(.bold)).foregroundColor(p.text)
                                        Spacer()
                                        Text("\(timeString(entry.startTime)) – \(timeString(entry.endTime))")
                                            .font(.caption.weight(.semibold)).foregroundColor(p.muted)
                                    }
                                    let place = [entry.building, entry.room].filter { !$0.isEmpty }.joined(separator: " · ")
                                    if !place.isEmpty {
                                        Text(place).font(.caption).foregroundColor(p.muted)
                                    }
                                    if isDifferentBuilding(entry) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "exclamationmark.triangle.fill")
                                            Text(diffWarningText(entry)).font(.caption.weight(.semibold))
                                        }
                                        .foregroundColor(p.amber)
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(p.amberBg).clipShape(Capsule())
                                    }
                                }
                                .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                                .background(p.bg).clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(p.border, lineWidth: 1))
                            }
                        }
                    }.cardStyle(p)
                }
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func majorityBuilding(for title: String) -> String? {
        let buildings = store.data.schedule.filter { $0.title == title && !$0.building.isEmpty }.map { $0.building }
        guard buildings.count > 1 else { return nil }
        let counts = Dictionary(grouping: buildings, by: { $0 }).mapValues { $0.count }
        guard let top = counts.max(by: { $0.value < $1.value }), top.value > 1 else { return nil }
        return top.key
    }
    func isDifferentBuilding(_ entry: ScheduleEntry) -> Bool {
        if entry.differentBuilding { return true }
        if let majority = majorityBuilding(for: entry.title), !entry.building.isEmpty, entry.building != majority { return true }
        return false
    }
    func diffWarningText(_ entry: ScheduleEntry) -> String {
        if let usual = entry.usualBuilding, !usual.isEmpty {
            return "مبنى مختلف اليوم (المعتاد: \(usual))"
        }
        if let majority = majorityBuilding(for: entry.title) {
            return "مبنى مختلف اليوم (المعتاد: \(majority))"
        }
        return "مبنى مختلف اليوم"
    }
}

// MARK: - الفلوس
struct MoneyView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    var body: some View {
        let p = Palette(scheme)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("الفلوس", "دخلك ومصاريفك والمتبقي", p)

                VStack(alignment: .leading, spacing: 10) {
                    summaryRow("الدخل الشهري", store.data.income.map(sar) ?? "غير مُدخل", p)
                    summaryRow("المصاريف الثابتة", "− \(sar(store.fixedTotal))", p)
                    summaryRow("الاشتراكات النشطة (شهريًا)", "− \(sar(store.subsMonthlyTotal))", p)
                    summaryRow("التكاليف المخططة القادمة", "− \(sar(store.upcomingPlannedTotal))", p)
                    Divider().background(p.border)
                    HStack {
                        Text("المتبقي").font(.headline).foregroundColor(p.text)
                        Spacer()
                        Text(sar(store.leftover)).font(.title.bold())
                            .foregroundColor(store.leftover >= 0 ? p.green : p.red)
                    }
                    Text("مصروف أكل الشهر \(sar(store.monthFood)) — للملاحظة فقط، ما يُخصم من المتبقي")
                    Text("مصاريفك الشخصية هالشهر \(sar(store.monthExpenses)) — تلقاها مفصّلة في قسم المصاريف")
                        .font(.caption).foregroundColor(p.muted)
                        .font(.caption).foregroundColor(p.muted)
                    Button { sheet = .settings } label: {
                        Text("تعديل الدخل").font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(p.primary).foregroundColor(.white).clipShape(Capsule())
                    }
                }.cardStyle(p)

                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("المصاريف الثابتة", actionTitle: "إضافة", p) { sheet = .fixed(nil) }
                    if store.data.fixedExpenses.isEmpty { emptyText("ما فيه مصاريف ثابتة بعد", p) }
                    ForEach(store.data.fixedExpenses.sorted { $0.amount > $1.amount }) { f in
                        Button { sheet = .fixed(f) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(f.name).foregroundColor(p.text).font(.body.weight(.semibold))
                                    if let day = f.dueDay {
                                        Text("يستحق \(relativeDayLabel(nextDate(dayOfMonth: day))) · يوم \(day)")
                                            .font(.caption).foregroundColor(p.muted)
                                    }
                                }
                                Spacer()
                                Text(sar(f.amount)).font(.body.weight(.semibold)).foregroundColor(p.text)
                            }.frame(minHeight: 44)
                        }
                    }
                }.cardStyle(p)

                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("التكاليف المخططة", actionTitle: "إضافة", p) { sheet = .planned(nil) }
                    if store.data.plannedCosts.isEmpty { emptyText("ما فيه تكاليف مخططة بعد", p) }
                    ForEach(store.data.plannedCosts.sorted { $0.date < $1.date }) { c in
                        let past = c.date < Calendar.current.startOfDay(for: Date())
                        Button { sheet = .planned(c) } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(c.name).foregroundColor(p.text).font(.body.weight(.semibold))
                                    Text("\(relativeDayLabel(c.date)) · \(shortDate(c.date))")
                                        .font(.caption).foregroundColor(p.muted)
                                    if let note = c.note, !note.isEmpty {
                                        Text(note).font(.caption).foregroundColor(p.muted)
                                    }
                                }
                                Spacer()
                                Text(sar(c.amount)).font(.body.weight(.semibold)).foregroundColor(p.text)
                            }.frame(minHeight: 44).opacity(past ? 0.45 : 1)
                        }
                    }
                }.cardStyle(p)
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func summaryRow(_ title: String, _ value: String, _ p: Palette) -> some View {
        HStack {
            Text(title).foregroundColor(p.muted)
            Spacer()
            Text(value).font(.body.weight(.semibold)).foregroundColor(p.text)
        }.frame(minHeight: 32)
    }
}


// MARK: - المصاريف الشخصية
struct ExpensesView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    var body: some View {
        let p = Palette(scheme)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("المصاريف", "مصاريفك الشخصية حسب النوع", p)

                VStack(alignment: .leading, spacing: 10) {
                    Text("مجموع مصاريفك").font(.headline).foregroundColor(.white.opacity(0.9))
                    Text(sar(store.monthExpenses)).font(.title.bold()).foregroundColor(.white)
                    Text("هالشهر").font(.subheadline).foregroundColor(.white.opacity(0.85))
                    Button { sheet = .expense(nil) } label: {
                        Text("أضف مصروف").font(.subheadline.weight(.bold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(Color.white).foregroundColor(p.primary)
                            .clipShape(Capsule())
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(p.primary)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: p.primary.opacity(0.3), radius: 10, y: 4)

                HStack(spacing: 10) {
                    expenseTotalCard("اليوم", store.todayExpenses, p)
                    expenseTotalCard("الأسبوع", store.weekExpenses, p)
                    expenseTotalCard("الشهر", store.monthExpenses, p)
                }

                // مجموع كل نوع هالشهر
                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("حسب النوع هالشهر", actionTitle: nil, p, action: nil)
                    let cats = ExpenseCategory.allCases.filter { store.monthExpenses(for: $0) > 0 }
                        .sorted { store.monthExpenses(for: $0) > store.monthExpenses(for: $1) }
                    if cats.isEmpty { emptyText("ما سجّلت مصاريف هالشهر بعد", p) }
                    ForEach(cats, id: \.self) { cat in
                        HStack(spacing: 10) {
                            Image(systemName: cat.icon)
                                .font(.body.weight(.semibold)).foregroundColor(p.primary)
                                .frame(width: 38, height: 38)
                                .background(p.primary.opacity(0.12)).clipShape(Circle())
                            Text(cat.rawValue).foregroundColor(p.text).font(.body.weight(.semibold))
                            Spacer()
                            Text(sar(store.monthExpenses(for: cat)))
                                .font(.body.weight(.semibold)).foregroundColor(p.text)
                        }.frame(minHeight: 44)
                        if cat != cats.last { Divider().background(p.border) }
                    }
                }.cardStyle(p)

                // كل المصاريف
                VStack(alignment: .leading, spacing: 8) {
                    sectionHeader("مصاريفك", actionTitle: "إضافة", p) { sheet = .expense(nil) }
                    let list = store.data.personalExpenses.sorted { $0.date > $1.date }
                    if list.isEmpty { emptyText("ما فيه مصاريف بعد، اضغط إضافة وسجّل أول مصروف", p) }
                    ForEach(list) { e in
                        Button { sheet = .expense(e) } label: {
                            HStack(spacing: 10) {
                                Image(systemName: e.category.icon)
                                    .font(.body.weight(.semibold)).foregroundColor(p.primary)
                                    .frame(width: 38, height: 38)
                                    .background(p.primary.opacity(0.12)).clipShape(Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(e.note.isEmpty ? e.category.rawValue : e.note)
                                        .foregroundColor(p.text).font(.body.weight(.semibold))
                                    Text("\(e.category.rawValue) · \(relativeDayLabel(e.date)) · \(shortDate(e.date))")
                                        .font(.caption).foregroundColor(p.muted)
                                }
                                Spacer()
                                Text(sar(e.amount)).font(.body.weight(.semibold)).foregroundColor(p.text)
                            }.frame(minHeight: 44)
                        }
                        if e.id != list.last?.id { Divider().background(p.border) }
                    }
                }.cardStyle(p)
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func expenseTotalCard(_ title: String, _ value: Double, _ p: Palette) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.caption.weight(.semibold)).foregroundColor(p.muted)
            Text(sar(value)).font(.headline).foregroundColor(p.text)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(p.card).clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(p.border, lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 6, y: 2)
    }
}

// MARK: - الاشتراكات
struct SubsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    @State private var filter: SubStatus? = nil
    var body: some View {
        let p = Palette(scheme)
        let shown = store.data.subscriptions
            .filter { filter == nil || $0.status == filter }
            .sorted { $0.renewalDate < $1.renewalDate }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    pageTitle("الاشتراكات", "\(store.activeSubs.count) نشط · \(sar(store.subsMonthlyTotal)) شهريًا", p)
                    Button { sheet = .sub(nil) } label: {
                        Image(systemName: "plus").font(.headline)
                            .frame(width: 44, height: 44)
                            .background(p.primary).foregroundColor(.white).clipShape(Circle())
                    }.accessibilityLabel("إضافة اشتراك")
                }
                HStack(spacing: 8) {
                    filterChip("الكل", nil, p)
                    filterChip("نشط", .active, p)
                    filterChip("موقوف", .paused, p)
                    filterChip("ملغي", .cancelled, p)
                    Spacer()
                }
                if shown.isEmpty {
                    VStack { emptyText("ما فيه اشتراكات هنا", p) }.cardStyle(p)
                }
                ForEach(shown) { sub in
                    let overdue = sub.status == .active && sub.renewalDate < Calendar.current.startOfDay(for: Date())
                    Button { sheet = .sub(sub) } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(sub.name).font(.body.weight(.bold)).foregroundColor(p.text)
                                Spacer()
                                statusBadge(sub.status, p)
                            }
                            HStack {
                                Text("\(sar(sub.price)) / \(sub.effectiveCycle == .yearly ? "سنة" : "شهر")")
                                    .font(.subheadline.weight(.semibold)).foregroundColor(p.text)
                                Spacer()
                                Text("التجديد \(relativeDayLabel(sub.renewalDate)) · \(shortDate(sub.renewalDate))")
                                    .font(.caption).foregroundColor(p.muted)
                            }
                            if overdue {
                                HStack(spacing: 6) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                    Text("موعد التجديد فات وهو نشط — حدّث التاريخ أو الحالة")
                                        .font(.caption.weight(.semibold))
                                }
                                .foregroundColor(p.amber)
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(p.amberBg).clipShape(Capsule())
                            }
                        }
                        .opacity(sub.status == .active ? 1 : 0.5)
                    }.cardStyle(p)
                }
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func filterChip(_ title: String, _ value: SubStatus?, _ p: Palette) -> some View {
        Button { withAnimation { filter = value } } label: {
            Text(title).font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14).frame(minHeight: 44)
                .background(filter == value ? p.primary : p.card)
                .foregroundColor(filter == value ? .white : p.text)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(p.border, lineWidth: 1))
        }
    }
    func statusBadge(_ status: SubStatus, _ p: Palette) -> some View {
        let color: Color = status == .active ? p.green : (status == .paused ? p.amber : p.red)
        return Text(status.rawValue).font(.caption.weight(.bold))
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(color.opacity(0.15)).foregroundColor(color).clipShape(Capsule())
    }
}

// MARK: - المهام
struct TasksView: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Binding var sheet: SheetKind?
    @State private var quickTitle = ""
    var body: some View {
        let p = Palette(scheme)
        let open = store.data.tasks.filter { !$0.done }.sorted {
            switch ($0.dueDate, $1.dueDate) {
            case let (a?, b?): return a < b
            case (_?, nil): return true
            case (nil, _?): return false
            case (nil, nil): return $0.title < $1.title
            }
        }
        let done = store.data.tasks.filter { $0.done }
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageTitle("المهام", "\(open.count) مفتوحة", p)
                HStack(spacing: 8) {
                    TextField("مهمة جديدة…", text: $quickTitle)
                        .padding(.horizontal, 14).frame(minHeight: 48)
                        .background(p.card).clipShape(Capsule())
                        .overlay(Capsule().stroke(p.border, lineWidth: 1))
                        .submitLabel(.done)
                        .onSubmit { addQuick() }
                    Button { addQuick() } label: {
                        Image(systemName: "plus").font(.headline)
                            .frame(width: 48, height: 48)
                            .background(p.primary).foregroundColor(.white).clipShape(Circle())
                    }.accessibilityLabel("إضافة مهمة")
                }
                VStack(alignment: .leading, spacing: 4) {
                    if open.isEmpty { emptyText("ما فيه مهام مفتوحة", p) }
                    ForEach(open) { task in taskRow(task, p) }
                }.cardStyle(p)
                if !done.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        sectionHeader("منجزة", actionTitle: nil, p, action: nil)
                        ForEach(done) { task in taskRow(task, p) }
                    }.cardStyle(p)
                }
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 110)
        }
    }
    func addQuick() {
        let title = quickTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        store.data.tasks.append(TaskItem(title: title, dueDate: nil, done: false))
        quickTitle = ""
    }
    func taskRow(_ task: TaskItem, _ p: Palette) -> some View {
        HStack(spacing: 6) {
            Button {
                if let i = store.data.tasks.firstIndex(where: { $0.id == task.id }) {
                    store.data.tasks[i].done.toggle()
                }
            } label: {
                Image(systemName: task.done ? "checkmark.circle.fill" : "circle")
                    .font(.title3).foregroundColor(task.done ? p.green : p.muted)
                    .frame(width: 44, height: 44)
            }.accessibilityLabel(task.done ? "إعادة \(task.title)" : "إنجاز \(task.title)")
            Button { sheet = .task(task) } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .strikethrough(task.done)
                        .foregroundColor(task.done ? p.muted : p.text)
                    if let d = task.dueDate {
                        let overdue = !task.done && d < Calendar.current.startOfDay(for: Date())
                        Text("\(relativeDayLabel(d)) · \(shortDate(d))")
                            .font(.caption).foregroundColor(overdue ? p.red : p.muted)
                    }
                    if let note = task.note, !note.isEmpty {
                        Text(note).font(.caption).foregroundColor(p.muted)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
        }
    }
}

// MARK: - النماذج
struct FormShell<Content: View>: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let title: String
    let error: String?
    let canDelete: Bool
    let onSave: () -> Void
    let onDelete: (() -> Void)?
    @ViewBuilder let content: () -> Content
    @State private var confirmDelete = false
    var body: some View {
        let p = Palette(scheme)
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content()
                    if let error {
                        Text(error).font(.subheadline.weight(.semibold)).foregroundColor(p.red)
                    }
                    Button(action: onSave) {
                        Text("حفظ").font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 50)
                            .background(p.primary).foregroundColor(.white).clipShape(Capsule())
                    }
                    if canDelete, let onDelete {
                        Button(role: .destructive) {
                            if confirmDelete { onDelete(); dismiss() }
                            else { withAnimation { confirmDelete = true } }
                        } label: {
                            Text(confirmDelete ? "متأكد؟ اضغط مرة ثانية للحذف" : "حذف")
                                .font(.subheadline.weight(.bold))
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background(p.red.opacity(0.12)).foregroundColor(p.red).clipShape(Capsule())
                        }
                    }
                }
                .padding(18)
            }
            .background(p.bg.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("إلغاء") { dismiss() }.frame(minHeight: 44)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }
}

func fieldLabel(_ text: String, _ p: Palette) -> some View {
    Text(text).font(.subheadline.weight(.semibold)).foregroundColor(p.muted)
}
func appFieldStyle(_ p: Palette) -> some ViewModifier { AppFieldStyle(p: p) }
struct AppFieldStyle: ViewModifier {
    let p: Palette
    func body(content: Content) -> some View {
        content.padding(.horizontal, 14).frame(minHeight: 48)
            .background(p.card).clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(p.border, lineWidth: 1))
    }
}
func parseAmount(_ text: String) -> Double? {
    let cleaned = text.replacingOccurrences(of: ",", with: ".")
        .replacingOccurrences(of: "٬", with: "")
        .trimmingCharacters(in: .whitespaces)
    guard let v = Double(cleaned), v > 0 else { return nil }
    return v
}
func amountText(_ v: Double?) -> String {
    guard let v else { return "" }
    return v.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(v)) : String(v)
}

struct SettingsForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    @State private var income = ""
    @State private var incomeDay = ""
    @State private var foodLimit = ""
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: "بياناتك", error: error, canDelete: false, onSave: save, onDelete: nil) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("الدخل الشهري (ر.س) — اتركه فارغًا إن ما تبغى", p)
                TextField("مثال: 8000", text: $income).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("يوم نزول الدخل (1–31)", p)
                TextField("مثال: 27", text: $incomeDay).keyboardType(.numberPad).modifier(appFieldStyle(p))
                fieldLabel("حد مصروف الأكل اليومي (ر.س)", p)
                TextField("مثال: 60", text: $foodLimit).keyboardType(.decimalPad).modifier(appFieldStyle(p))
            }
        }
        .onAppear {
            income = amountText(store.data.income)
            incomeDay = store.data.incomeDay.map(String.init) ?? ""
            foodLimit = amountText(store.data.foodLimit)
        }
    }
    func save() {
        var newIncome: Double? = nil, newDay: Int? = nil, newLimit: Double? = nil
        if !income.trimmingCharacters(in: .whitespaces).isEmpty {
            guard let v = parseAmount(income) else { error = "الدخل لازم يكون رقمًا أكبر من صفر"; return }
            newIncome = v
        }
        if !incomeDay.trimmingCharacters(in: .whitespaces).isEmpty {
            guard let d = Int(incomeDay.trimmingCharacters(in: .whitespaces)), (1...31).contains(d) else {
                error = "يوم نزول الدخل لازم يكون بين 1 و31"; return
            }
            newDay = d
        }
        if !foodLimit.trimmingCharacters(in: .whitespaces).isEmpty {
            guard let v = parseAmount(foodLimit) else { error = "حد الأكل لازم يكون رقمًا أكبر من صفر"; return }
            newLimit = v
        }
        store.data.income = newIncome
        store.data.incomeDay = newDay
        store.data.foodLimit = newLimit
        dismiss()
    }
}

struct FoodForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: FoodLog?
    @State private var amount = ""
    @State private var note = ""
    @State private var date = Date()
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "مصروف أكل" : "تعديل مصروف أكل", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.foodLogs.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("المبلغ (ر.س)", p)
                TextField("مثال: 45", text: $amount).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("ملاحظة (اختياري)", p)
                TextField("وش أكلت؟", text: $note).modifier(appFieldStyle(p))
                fieldLabel("التاريخ", p)
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onAppear {
            if let e = existing { amount = amountText(e.amount); note = e.note; date = e.date }
        }
    }
    func save() {
        guard let v = parseAmount(amount) else { error = "المبلغ لازم يكون رقمًا أكبر من صفر"; return }
        if let e = existing, let i = store.data.foodLogs.firstIndex(where: { $0.id == e.id }) {
            store.data.foodLogs[i].amount = v
            store.data.foodLogs[i].note = note.trimmingCharacters(in: .whitespaces)
            store.data.foodLogs[i].date = date
        } else {
            store.data.foodLogs.append(FoodLog(amount: v, note: note.trimmingCharacters(in: .whitespaces), date: date))
        }
        dismiss()
    }
}


struct ExpenseForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: PersonalExpense?
    @State private var amount = ""
    @State private var category: ExpenseCategory = .food
    @State private var note = ""
    @State private var date = Date()
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "مصروف جديد" : "تعديل مصروف", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.personalExpenses.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("نوع الصرف", p)
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                    ForEach(ExpenseCategory.allCases, id: \.self) { cat in
                        Button { category = cat } label: {
                            VStack(spacing: 6) {
                                Image(systemName: cat.icon).font(.title3.weight(.semibold))
                                Text(cat.rawValue).font(.caption.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .foregroundColor(category == cat ? .white : p.text)
                            .background(category == cat ? p.primary : p.card)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14)
                                .stroke(category == cat ? p.primary : p.border, lineWidth: 1))
                        }
                        .accessibilityLabel(cat.rawValue)
                    }
                }
                fieldLabel("المبلغ (ر.س)", p)
                TextField("مثال: 50", text: $amount).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("ملاحظة (اختياري)", p)
                TextField("في وش صرفته؟", text: $note).modifier(appFieldStyle(p))
                fieldLabel("التاريخ", p)
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .onAppear {
            if let e = existing {
                amount = amountText(e.amount); category = e.category; note = e.note; date = e.date
            }
        }
    }
    func save() {
        guard let v = parseAmount(amount) else { error = "المبلغ لازم يكون رقمًا أكبر من صفر"; return }
        let cleanNote = note.trimmingCharacters(in: .whitespaces)
        if let e = existing, let i = store.data.personalExpenses.firstIndex(where: { $0.id == e.id }) {
            store.data.personalExpenses[i].amount = v
            store.data.personalExpenses[i].category = category
            store.data.personalExpenses[i].note = cleanNote
            store.data.personalExpenses[i].date = date
        } else {
            store.data.personalExpenses.append(
                PersonalExpense(amount: v, category: category, note: cleanNote, date: date))
        }
        dismiss()
    }
}

struct ScheduleForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: ScheduleEntry?
    @State private var title = ""
    @State private var weekday = 1
    @State private var start = Date()
    @State private var end = Date().addingTimeInterval(3600)
    @State private var building = ""
    @State private var room = ""
    @State private var different = false
    @State private var usual = ""
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "حصة جديدة" : "تعديل الحصة", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.schedule.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("المادة", p)
                TextField("اسم المادة", text: $title).modifier(appFieldStyle(p))
                fieldLabel("اليوم", p)
                Picker("", selection: $weekday) {
                    ForEach(1...7, id: \.self) { Text(weekdayNames[$0]).tag($0) }
                }.pickerStyle(.segmented)
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        fieldLabel("من", p)
                        DatePicker("", selection: $start, displayedComponents: .hourAndMinute).labelsHidden()
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        fieldLabel("إلى", p)
                        DatePicker("", selection: $end, displayedComponents: .hourAndMinute).labelsHidden()
                    }
                    Spacer()
                }
                fieldLabel("المبنى", p)
                TextField("المبنى", text: $building).modifier(appFieldStyle(p))
                fieldLabel("القاعة", p)
                TextField("القاعة", text: $room).modifier(appFieldStyle(p))
                Toggle("هذه الحصة بمبنى مختلف عن المعتاد", isOn: $different)
                    .tint(p.primary).frame(minHeight: 44)
                if different {
                    fieldLabel("المبنى المعتاد", p)
                    TextField("المبنى المعتاد", text: $usual).modifier(appFieldStyle(p))
                }
            }
        }
        .onAppear {
            if let e = existing {
                title = e.title; weekday = e.weekday; start = e.startTime; end = e.endTime
                building = e.building; room = e.room; different = e.differentBuilding
                usual = e.usualBuilding ?? ""
            }
        }
    }
    func save() {
        let name = title.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { error = "اكتب اسم المادة"; return }
        let cal = Calendar.current
        let s = cal.dateComponents([.hour, .minute], from: start)
        let e = cal.dateComponents([.hour, .minute], from: end)
        guard (e.hour! * 60 + e.minute!) > (s.hour! * 60 + s.minute!) else {
            error = "وقت النهاية لازم يكون بعد وقت البداية"; return
        }
        let entry = ScheduleEntry(
            id: existing?.id ?? UUID(), title: name, weekday: weekday,
            startTime: start, endTime: end,
            building: building.trimmingCharacters(in: .whitespaces),
            room: room.trimmingCharacters(in: .whitespaces),
            differentBuilding: different,
            usualBuilding: different && !usual.trimmingCharacters(in: .whitespaces).isEmpty
                ? usual.trimmingCharacters(in: .whitespaces) : nil)
        if let ex = existing, let i = store.data.schedule.firstIndex(where: { $0.id == ex.id }) {
            store.data.schedule[i] = entry
        } else { store.data.schedule.append(entry) }
        dismiss()
    }
}

struct FixedForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: FixedExpense?
    @State private var name = ""
    @State private var amount = ""
    @State private var dueDay = ""
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "مصروف ثابت" : "تعديل مصروف ثابت", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.fixedExpenses.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("الاسم", p)
                TextField("مثال: إيجار", text: $name).modifier(appFieldStyle(p))
                fieldLabel("المبلغ الشهري (ر.س)", p)
                TextField("المبلغ", text: $amount).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("يوم الاستحقاق (1–31، اختياري)", p)
                TextField("مثال: 25", text: $dueDay).keyboardType(.numberPad).modifier(appFieldStyle(p))
            }
        }
        .onAppear {
            if let e = existing {
                name = e.name; amount = amountText(e.amount)
                dueDay = e.dueDay.map(String.init) ?? ""
            }
        }
    }
    func save() {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { error = "اكتب الاسم"; return }
        guard let v = parseAmount(amount) else { error = "المبلغ لازم يكون رقمًا أكبر من صفر"; return }
        var day: Int? = nil
        if !dueDay.trimmingCharacters(in: .whitespaces).isEmpty {
            guard let d = Int(dueDay.trimmingCharacters(in: .whitespaces)), (1...31).contains(d) else {
                error = "يوم الاستحقاق لازم يكون بين 1 و31"; return
            }
            day = d
        }
        let item = FixedExpense(id: existing?.id ?? UUID(), name: n, amount: v, dueDay: day)
        if let e = existing, let i = store.data.fixedExpenses.firstIndex(where: { $0.id == e.id }) {
            store.data.fixedExpenses[i] = item
        } else { store.data.fixedExpenses.append(item) }
        dismiss()
    }
}

struct PlannedForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: PlannedCost?
    @State private var name = ""
    @State private var amount = ""
    @State private var date = Date()
    @State private var note = ""
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "تكلفة مخططة" : "تعديل تكلفة مخططة", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.plannedCosts.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("الاسم", p)
                TextField("وش التكلفة؟", text: $name).modifier(appFieldStyle(p))
                fieldLabel("المبلغ (ر.س)", p)
                TextField("المبلغ", text: $amount).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("التاريخ", p)
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
                fieldLabel("ملاحظة (اختياري)", p)
                TextField("ملاحظة", text: $note).modifier(appFieldStyle(p))
            }
        }
        .onAppear {
            if let e = existing { name = e.name; amount = amountText(e.amount); date = e.date; note = e.note ?? "" }
        }
    }
    func save() {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { error = "اكتب الاسم"; return }
        guard let v = parseAmount(amount) else { error = "المبلغ لازم يكون رقمًا أكبر من صفر"; return }
        let item = PlannedCost(id: existing?.id ?? UUID(), name: n, amount: v, date: date,
                               note: note.trimmingCharacters(in: .whitespaces).isEmpty ? nil : note.trimmingCharacters(in: .whitespaces))
        if let e = existing, let i = store.data.plannedCosts.firstIndex(where: { $0.id == e.id }) {
            store.data.plannedCosts[i] = item
        } else { store.data.plannedCosts.append(item) }
        dismiss()
    }
}

struct SubForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: Subscription?
    @State private var name = ""
    @State private var price = ""
    @State private var cycle: SubCycle = .monthly
    @State private var renewal = Date()
    @State private var status: SubStatus = .active
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "اشتراك جديد" : "تعديل الاشتراك", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.subscriptions.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("الاسم", p)
                TextField("اسم الاشتراك", text: $name).modifier(appFieldStyle(p))
                fieldLabel("السعر (ر.س)", p)
                TextField("السعر", text: $price).keyboardType(.decimalPad).modifier(appFieldStyle(p))
                fieldLabel("الدورة", p)
                Picker("", selection: $cycle) {
                    ForEach(SubCycle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
                fieldLabel("تاريخ التجديد", p)
                DatePicker("", selection: $renewal, displayedComponents: .date)
                    .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
                fieldLabel("الحالة", p)
                Picker("", selection: $status) {
                    ForEach(SubStatus.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }.pickerStyle(.segmented)
            }
        }
        .onAppear {
            if let e = existing {
                name = e.name; price = amountText(e.price); cycle = e.effectiveCycle
                renewal = e.renewalDate; status = e.status
            }
        }
    }
    func save() {
        let n = name.trimmingCharacters(in: .whitespaces)
        guard !n.isEmpty else { error = "اكتب اسم الاشتراك"; return }
        guard let v = parseAmount(price) else { error = "السعر لازم يكون رقمًا أكبر من صفر"; return }
        let item = Subscription(id: existing?.id ?? UUID(), name: n, price: v,
                                renewalDate: renewal, status: status, cycle: cycle)
        if let e = existing, let i = store.data.subscriptions.firstIndex(where: { $0.id == e.id }) {
            store.data.subscriptions[i] = item
        } else { store.data.subscriptions.append(item) }
        dismiss()
    }
}

struct TaskForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dismiss) private var dismiss
    let existing: TaskItem?
    @State private var title = ""
    @State private var hasDate = false
    @State private var date = Date()
    @State private var note = ""
    @State private var error: String? = nil
    var body: some View {
        let p = Palette(scheme)
        FormShell(title: existing == nil ? "مهمة جديدة" : "تعديل المهمة", error: error,
                  canDelete: existing != nil, onSave: save,
                  onDelete: { if let e = existing { store.data.tasks.removeAll { $0.id == e.id } } }) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("العنوان", p)
                TextField("وش المهمة؟", text: $title).modifier(appFieldStyle(p))
                Toggle("لها تاريخ استحقاق", isOn: $hasDate).tint(p.primary).frame(minHeight: 44)
                if hasDate {
                    DatePicker("", selection: $date, displayedComponents: .date)
                        .labelsHidden().frame(maxWidth: .infinity, alignment: .leading)
                }
                fieldLabel("ملاحظة (اختياري)", p)
                TextField("ملاحظة", text: $note).modifier(appFieldStyle(p))
            }
        }
        .onAppear {
            if let e = existing {
                title = e.title; hasDate = e.dueDate != nil
                date = e.dueDate ?? Date(); note = e.note ?? ""
            }
        }
    }
    func save() {
        let t = title.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { error = "اكتب عنوان المهمة"; return }
        let item = TaskItem(id: existing?.id ?? UUID(), title: t,
                            dueDate: hasDate ? date : nil,
                            done: existing?.done ?? false,
                            note: note.trimmingCharacters(in: .whitespaces).isEmpty ? nil : note.trimmingCharacters(in: .whitespaces))
        if let e = existing, let i = store.data.tasks.firstIndex(where: { $0.id == e.id }) {
            store.data.tasks[i] = item
        } else { store.data.tasks.append(item) }
        dismiss()
    }
}
