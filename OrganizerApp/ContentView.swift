import SwiftUI

struct ContentView: View {
    @State private var tab = 0
    private let tabs: [(String, String)] = [
        ("اليوم", "sun.max.fill"),
        ("الجدول", "calendar"),
        ("الفلوس", "banknote.fill"),
        ("الاشتراكات", "arrow.triangle.2.circlepath"),
        ("المهام", "checklist")
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case 0: TodayView()
                case 1: ScheduleView()
                case 2: MoneyView()
                case 3: SubsView()
                default: TasksView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 4) {
                ForEach(0..<tabs.count, id: \.self) { i in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { tab = i }
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: tabs[i].1).font(.system(size: 18, weight: .semibold))
                            Text(tabs[i].0).font(.caption2.weight(.semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .foregroundColor(tab == i ? .white : .primary.opacity(0.65))
                        .background(
                            Capsule()
                                .fill(tab == i ? Color.accentColor : Color.clear)
                        )
                    }
                }
            }
            .padding(6)
            .background(.ultraThinMaterial, in: Capsule())
            .overlay(Capsule().stroke(Color.primary.opacity(0.12), lineWidth: 1))
            .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
            .padding(.horizontal, 14)
            .padding(.bottom, 8)
        }
    }
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 18))
    }
}

struct EmptyNote: View {
    let text: String
    var body: some View {
        Text(text).font(.subheadline).foregroundColor(.secondary)
            .frame(maxWidth: .infinity, alignment: .center).padding(.vertical, 18)
    }
}

// MARK: - اليوم
struct TodayView: View {
    @EnvironmentObject var store: Store
    @State private var showFood = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    Card {
                        HStack {
                            Text("مصروف الأكل اليوم").font(.headline)
                            Spacer()
                            Button { showFood = true } label: {
                                Label("سجّل", systemImage: "plus.circle.fill")
                            }
                        }
                        Text(sar(store.todayFood)).font(.system(size: 34, weight: .bold))
                        if store.data.foodLimit > 0 {
                            ProgressView(value: min(store.todayFood, store.data.foodLimit), total: store.data.foodLimit)
                                .tint(store.todayFood > store.data.foodLimit ? .red : .green)
                            Text(store.todayFood > store.data.foodLimit
                                 ? "تجاوزت حدك اليومي \(sar(store.data.foodLimit)) بـ \(sar(store.todayFood - store.data.foodLimit))"
                                 : "باقي لك \(sar(store.data.foodLimit - store.todayFood)) من حدك اليومي \(sar(store.data.foodLimit))")
                                .font(.subheadline).foregroundColor(.secondary)
                        } else {
                            Text("ما حددت حدًا يوميًا بعد").font(.subheadline).foregroundColor(.secondary)
                        }
                        HStack {
                            Label("الأسبوع: \(sar(store.weekFood))", systemImage: "calendar")
                            Spacer()
                            Label("الشهر: \(sar(store.monthFood))", systemImage: "calendar.badge.clock")
                        }.font(.subheadline)
                    }

                    Card {
                        Text("القادم قريبًا").font(.headline)
                        let upcoming = upcomingItems()
                        if upcoming.isEmpty {
                            EmptyNote(text: "ما فيه شيء قادم. أضف اشتراكات أو مهام أو تكاليف مخططة.")
                        } else {
                            ForEach(upcoming, id: \.0) { item in
                                HStack {
                                    Image(systemName: item.2).foregroundColor(.accentColor)
                                    Text(item.0)
                                    Spacer()
                                    Text(item.1).foregroundColor(.secondary).font(.subheadline)
                                }
                            }
                        }
                    }

                    Card {
                        Text("دخلك القادم").font(.headline)
                        if let date = store.nextIncomeDate {
                            HStack {
                                Text(sar(store.data.income)).font(.title3.bold())
                                Spacer()
                                Text(date, style: .date).foregroundColor(.secondary)
                            }
                        } else {
                            EmptyNote(text: "أدخل دخلك وتاريخ نزوله من «كمّل بياناتك».")
                        }
                    }

                    Button { showSettings = true } label: {
                        Label("كمّل بياناتك", systemImage: "slider.horizontal.3")
                            .frame(maxWidth: .infinity).padding(.vertical, 6)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
                .padding(.bottom, 90)
            }
            .navigationTitle("اليوم")
            .sheet(isPresented: $showFood) { FoodForm() }
            .sheet(isPresented: $showSettings) { SettingsForm() }
        }
    }

    func upcomingItems() -> [(String, String, String)] {
        var items: [(String, Date, String)] = []
        for s in store.data.subscriptions where s.status == .active {
            items.append(("تجديد \(s.name) — \(sar(s.price))", s.renewalDate, "arrow.triangle.2.circlepath"))
        }
        for t in store.data.tasks where !t.done {
            items.append((t.title, t.dueDate, "checklist"))
        }
        for p in store.data.plannedCosts {
            items.append(("\(p.name) — \(sar(p.amount))", p.date, "banknote"))
        }
        let fmt = DateFormatter(); fmt.locale = Locale(identifier: "ar_SA"); fmt.dateStyle = .medium
        return items.sorted { $0.1 < $1.1 }.prefix(6).map { ($0.0, fmt.string(from: $0.1), $0.2) }
    }
}

struct FoodForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State private var amount = ""
    @State private var note = ""
    var body: some View {
        NavigationStack {
            Form {
                TextField("المبلغ بالريال", text: $amount).keyboardType(.decimalPad)
                TextField("ملاحظة (اختياري)", text: $note)
                if !store.data.foodLogs.isEmpty {
                    Section("سجلاتك") {
                        ForEach(store.data.foodLogs.sorted { $0.date > $1.date }) { log in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(sar(log.amount)).bold()
                                    if !log.note.isEmpty { Text(log.note).font(.caption).foregroundColor(.secondary) }
                                }
                                Spacer()
                                Text(log.date, style: .date).font(.caption).foregroundColor(.secondary)
                            }
                        }
                        .onDelete { idx in
                            let sorted = store.data.foodLogs.sorted { $0.date > $1.date }
                            for i in idx { store.data.foodLogs.removeAll { $0.id == sorted[i].id } }
                        }
                    }
                }
            }
            .navigationTitle("مصروف أكل")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        if let v = Double(amount), v > 0 {
                            store.data.foodLogs.append(FoodLog(amount: v, note: note, date: Date()))
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SettingsForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State private var income = ""
    @State private var incomeDay = 1
    @State private var foodLimit = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("الدخل") {
                    TextField("الدخل الشهري بالريال", text: $income).keyboardType(.decimalPad)
                    Stepper("يوم نزول الدخل: \(incomeDay)", value: $incomeDay, in: 1...28)
                }
                Section("الأكل") {
                    TextField("الحد اليومي لمصروف الأكل", text: $foodLimit).keyboardType(.decimalPad)
                }
            }
            .navigationTitle("بياناتك")
            .onAppear {
                income = store.data.income > 0 ? "\(store.data.income)" : ""
                incomeDay = store.data.incomeDay
                foodLimit = store.data.foodLimit > 0 ? "\(store.data.foodLimit)" : ""
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        store.data.income = Double(income) ?? 0
                        store.data.incomeDay = incomeDay
                        store.data.foodLimit = Double(foodLimit) ?? 0
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - الجدول
struct ScheduleView: View {
    @EnvironmentObject var store: Store
    @State private var editing: ScheduleEntry? = nil
    @State private var adding = false
    var body: some View {
        NavigationStack {
            List {
                if store.data.schedule.isEmpty {
                    EmptyNote(text: "جدولك فاضي. أضف محاضراتك أو التزاماتك الأسبوعية.")
                }
                ForEach(1...7, id: \.self) { day in
                    let entries = store.data.schedule.filter { $0.weekday == day }
                        .sorted { $0.startTime < $1.startTime }
                    if !entries.isEmpty {
                        Section(weekdayNames[day]) {
                            ForEach(entries) { e in
                                Button { editing = e } label: {
                                    VStack(alignment: .leading, spacing: 4) {
                                        HStack {
                                            Text(e.title).bold().foregroundColor(.primary)
                                            if e.differentBuilding {
                                                Label("مبنى مختلف", systemImage: "exclamationmark.triangle.fill")
                                                    .font(.caption.bold()).foregroundColor(.orange)
                                            }
                                        }
                                        Text("\(time(e.startTime)) – \(time(e.endTime))")
                                            .font(.subheadline).foregroundColor(.secondary)
                                        if !e.building.isEmpty || !e.room.isEmpty {
                                            Text([e.building, e.room].filter { !$0.isEmpty }.joined(separator: " — "))
                                                .font(.subheadline)
                                                .foregroundColor(e.differentBuilding ? .orange : .secondary)
                                        }
                                    }
                                }
                            }
                            .onDelete { idx in
                                for i in idx { store.data.schedule.removeAll { $0.id == entries[i].id } }
                            }
                        }
                    }
                }
            }
            .navigationTitle("الجدول")
            .toolbar { Button { adding = true } label: { Image(systemName: "plus") } }
            .sheet(isPresented: $adding) { ScheduleForm(entry: nil) }
            .sheet(item: $editing) { e in ScheduleForm(entry: e) }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 80) }
        }
    }
    func time(_ d: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ar_SA"); f.timeStyle = .short
        return f.string(from: d)
    }
}

struct ScheduleForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let entry: ScheduleEntry?
    @State private var title = ""
    @State private var weekday = 1
    @State private var start = Date()
    @State private var end = Date()
    @State private var building = ""
    @State private var room = ""
    @State private var diff = false
    var body: some View {
        NavigationStack {
            Form {
                TextField("المادة / الالتزام", text: $title)
                Picker("اليوم", selection: $weekday) {
                    ForEach(1...7, id: \.self) { Text(weekdayNames[$0]).tag($0) }
                }
                DatePicker("من", selection: $start, displayedComponents: .hourAndMinute)
                DatePicker("إلى", selection: $end, displayedComponents: .hourAndMinute)
                TextField("المبنى", text: $building)
                TextField("القاعة", text: $room)
                Toggle("في هذا اليوم بمبنى مختلف", isOn: $diff)
            }
            .navigationTitle(entry == nil ? "إضافة للجدول" : "تعديل")
            .onAppear {
                if let e = entry {
                    title = e.title; weekday = e.weekday; start = e.startTime; end = e.endTime
                    building = e.building; room = e.room; diff = e.differentBuilding
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let e = ScheduleEntry(id: entry?.id ?? UUID(), title: title, weekday: weekday,
                                              startTime: start, endTime: end, building: building,
                                              room: room, differentBuilding: diff)
                        if let i = store.data.schedule.firstIndex(where: { $0.id == e.id }) {
                            store.data.schedule[i] = e
                        } else { store.data.schedule.append(e) }
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - الفلوس
struct MoneyView: View {
    @EnvironmentObject var store: Store
    @State private var addingFixed = false
    @State private var addingPlanned = false
    @State private var editingFixed: FixedExpense? = nil
    @State private var editingPlanned: PlannedCost? = nil
    var body: some View {
        NavigationStack {
            List {
                Section("الملخص") {
                    row("الدخل الشهري", sar(store.data.income))
                    row("المصاريف الثابتة", sar(store.fixedTotal))
                    row("الاشتراكات النشطة", sar(store.subsTotal))
                    row("التكاليف المخططة", sar(store.plannedTotal))
                    HStack {
                        Text("المتبقي").bold()
                        Spacer()
                        Text(sar(store.leftover)).bold()
                            .foregroundColor(store.leftover < 0 ? .red : .green)
                    }
                }
                Section {
                    if store.data.fixedExpenses.isEmpty { EmptyNote(text: "ما فيه مصاريف ثابتة بعد.") }
                    ForEach(store.data.fixedExpenses) { f in
                        Button { editingFixed = f } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(f.name).foregroundColor(.primary)
                                    Text("يوم \(f.dueDay) من كل شهر").font(.caption).foregroundColor(.secondary)
                                }
                                Spacer(); Text(sar(f.amount)).foregroundColor(.primary)
                            }
                        }
                    }
                    .onDelete { store.data.fixedExpenses.remove(atOffsets: $0) }
                } header: {
                    HStack { Text("المصاريف الثابتة"); Spacer()
                        Button { addingFixed = true } label: { Image(systemName: "plus.circle") } }
                }
                Section {
                    if store.data.plannedCosts.isEmpty { EmptyNote(text: "ما فيه تكاليف مخططة بعد.") }
                    ForEach(store.data.plannedCosts.sorted { $0.date < $1.date }) { p in
                        Button { editingPlanned = p } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(p.name).foregroundColor(.primary)
                                    Text(p.date, style: .date).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer(); Text(sar(p.amount)).foregroundColor(.primary)
                            }
                        }
                    }
                    .onDelete { idx in
                        let sorted = store.data.plannedCosts.sorted { $0.date < $1.date }
                        for i in idx { store.data.plannedCosts.removeAll { $0.id == sorted[i].id } }
                    }
                } header: {
                    HStack { Text("تكاليف مخططة قادمة"); Spacer()
                        Button { addingPlanned = true } label: { Image(systemName: "plus.circle") } }
                }
            }
            .navigationTitle("الفلوس")
            .sheet(isPresented: $addingFixed) { FixedForm(item: nil) }
            .sheet(item: $editingFixed) { FixedForm(item: $0) }
            .sheet(isPresented: $addingPlanned) { PlannedForm(item: nil) }
            .sheet(item: $editingPlanned) { PlannedForm(item: $0) }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 80) }
        }
    }
    func row(_ t: String, _ v: String) -> some View {
        HStack { Text(t); Spacer(); Text(v).foregroundColor(.secondary) }
    }
}

struct FixedForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let item: FixedExpense?
    @State private var name = ""; @State private var amount = ""; @State private var day = 1
    var body: some View {
        NavigationStack {
            Form {
                TextField("الاسم", text: $name)
                TextField("المبلغ بالريال", text: $amount).keyboardType(.decimalPad)
                Stepper("يوم الاستحقاق: \(day)", value: $day, in: 1...31)
            }
            .navigationTitle(item == nil ? "مصروف ثابت" : "تعديل")
            .onAppear { if let i = item { name = i.name; amount = "\(i.amount)"; day = i.dueDay } }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let f = FixedExpense(id: item?.id ?? UUID(), name: name,
                                             amount: Double(amount) ?? 0, dueDay: day)
                        if let i = store.data.fixedExpenses.firstIndex(where: { $0.id == f.id }) {
                            store.data.fixedExpenses[i] = f
                        } else { store.data.fixedExpenses.append(f) }
                        dismiss()
                    }
                }
            }
        }
    }
}

struct PlannedForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let item: PlannedCost?
    @State private var name = ""; @State private var amount = ""; @State private var date = Date()
    var body: some View {
        NavigationStack {
            Form {
                TextField("الاسم", text: $name)
                TextField("المبلغ بالريال", text: $amount).keyboardType(.decimalPad)
                DatePicker("التاريخ", selection: $date, displayedComponents: .date)
            }
            .navigationTitle(item == nil ? "تكلفة مخططة" : "تعديل")
            .onAppear { if let i = item { name = i.name; amount = "\(i.amount)"; date = i.date } }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let p = PlannedCost(id: item?.id ?? UUID(), name: name,
                                            amount: Double(amount) ?? 0, date: date)
                        if let i = store.data.plannedCosts.firstIndex(where: { $0.id == p.id }) {
                            store.data.plannedCosts[i] = p
                        } else { store.data.plannedCosts.append(p) }
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - الاشتراكات
struct SubsView: View {
    @EnvironmentObject var store: Store
    @State private var adding = false
    @State private var editing: Subscription? = nil
    var body: some View {
        NavigationStack {
            List {
                if store.data.subscriptions.isEmpty {
                    EmptyNote(text: "ما فيه اشتراكات بعد. أضف اشتراكاتك بسعرها وتاريخ تجديدها.")
                }
                ForEach(store.data.subscriptions.sorted { $0.renewalDate < $1.renewalDate }) { s in
                    Button { editing = s } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(s.name).bold().foregroundColor(.primary)
                                Text("التجديد: \(s.renewalDate, style: .date)")
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(sar(s.price)).foregroundColor(.primary)
                                Text(s.status.rawValue).font(.caption.bold())
                                    .padding(.horizontal, 8).padding(.vertical, 2)
                                    .background(color(s.status).opacity(0.18), in: Capsule())
                                    .foregroundColor(color(s.status))
                            }
                        }
                    }
                }
                .onDelete { idx in
                    let sorted = store.data.subscriptions.sorted { $0.renewalDate < $1.renewalDate }
                    for i in idx { store.data.subscriptions.removeAll { $0.id == sorted[i].id } }
                }
            }
            .navigationTitle("الاشتراكات")
            .toolbar { Button { adding = true } label: { Image(systemName: "plus") } }
            .sheet(isPresented: $adding) { SubForm(item: nil) }
            .sheet(item: $editing) { SubForm(item: $0) }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 80) }
        }
    }
    func color(_ s: SubStatus) -> Color {
        switch s { case .active: return .green; case .paused: return .orange; case .cancelled: return .red }
    }
}

struct SubForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let item: Subscription?
    @State private var name = ""; @State private var price = ""
    @State private var date = Date(); @State private var status: SubStatus = .active
    var body: some View {
        NavigationStack {
            Form {
                TextField("اسم الاشتراك", text: $name)
                TextField("السعر بالريال", text: $price).keyboardType(.decimalPad)
                DatePicker("تاريخ التجديد", selection: $date, displayedComponents: .date)
                Picker("الحالة", selection: $status) {
                    ForEach(SubStatus.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
            }
            .navigationTitle(item == nil ? "اشتراك جديد" : "تعديل الاشتراك")
            .onAppear {
                if let i = item { name = i.name; price = "\(i.price)"; date = i.renewalDate; status = i.status }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let s = Subscription(id: item?.id ?? UUID(), name: name,
                                             price: Double(price) ?? 0, renewalDate: date, status: status)
                        if let i = store.data.subscriptions.firstIndex(where: { $0.id == s.id }) {
                            store.data.subscriptions[i] = s
                        } else { store.data.subscriptions.append(s) }
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - المهام
struct TasksView: View {
    @EnvironmentObject var store: Store
    @State private var adding = false
    @State private var editing: TaskItem? = nil
    var body: some View {
        NavigationStack {
            List {
                if store.data.tasks.isEmpty {
                    EmptyNote(text: "ما فيه مهام بعد. أضف مهمة بتاريخ استحقاقها.")
                }
                ForEach(store.data.tasks.sorted { ($0.done ? 1 : 0, $0.dueDate) < ($1.done ? 1 : 0, $1.dueDate) }) { t in
                    HStack {
                        Button {
                            if let i = store.data.tasks.firstIndex(where: { $0.id == t.id }) {
                                store.data.tasks[i].done.toggle()
                            }
                        } label: {
                            Image(systemName: t.done ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(t.done ? .green : .secondary)
                                .font(.title3)
                        }
                        Button { editing = t } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(t.title)
                                    .strikethrough(t.done)
                                    .foregroundColor(t.done ? .secondary : .primary)
                                Text(t.dueDate, style: .date)
                                    .font(.caption)
                                    .foregroundColor(!t.done && t.dueDate < Date() ? .red : .secondary)
                            }
                        }
                    }
                }
                .onDelete { idx in
                    let sorted = store.data.tasks.sorted { ($0.done ? 1 : 0, $0.dueDate) < ($1.done ? 1 : 0, $1.dueDate) }
                    for i in idx { store.data.tasks.removeAll { $0.id == sorted[i].id } }
                }
            }
            .navigationTitle("المهام")
            .toolbar { Button { adding = true } label: { Image(systemName: "plus") } }
            .sheet(isPresented: $adding) { TaskForm(item: nil) }
            .sheet(item: $editing) { TaskForm(item: $0) }
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 80) }
        }
    }
}

struct TaskForm: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let item: TaskItem?
    @State private var title = ""; @State private var date = Date()
    var body: some View {
        NavigationStack {
            Form {
                TextField("المهمة", text: $title)
                DatePicker("تاريخ الاستحقاق", selection: $date, displayedComponents: .date)
            }
            .navigationTitle(item == nil ? "مهمة جديدة" : "تعديل المهمة")
            .onAppear { if let i = item { title = i.title; date = i.dueDate } }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("إلغاء") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("حفظ") {
                        let t = TaskItem(id: item?.id ?? UUID(), title: title, dueDate: date, done: item?.done ?? false)
                        if let i = store.data.tasks.firstIndex(where: { $0.id == t.id }) {
                            store.data.tasks[i] = t
                        } else { store.data.tasks.append(t) }
                        dismiss()
                    }
                }
            }
        }
    }
}
