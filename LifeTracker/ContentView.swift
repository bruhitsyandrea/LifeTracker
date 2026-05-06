//
//  ContentView.swift
//  LifeTracker
//

//
//  ContentView.swift
//  LifeTracker
//

import SwiftUI
import ConfettiSwiftUI

// MARK: - Models

struct Activity: Identifiable, Codable {
    var id = UUID()
    var name: String
    var emoji: String = "🌈"
    var colorHex: String = "mint"
    var history: [DailyRecord] = []
    var target: Int? = nil
}

struct DailyRecord: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var count: Int
}

struct JobApplication: Identifiable, Codable {
    var id = UUID()
    var company: String
    var role: String
    var status: JobStatus
    var appliedDate: Date
    var notes: String = ""
    var jobLink: String = ""
    var jobDescription: String = ""

    enum JobStatus: String, Codable, CaseIterable {
        case applied = "Applied"
        case phoneScreen = "Phone Screen"
        case interview = "Interview"
        case offer = "Offer 🎉"
        case rejected = "Rejected"
        case ghosted = "Ghosted 👻"

        var color: Color {
            switch self {
            case .applied: return .blue
            case .phoneScreen: return .orange
            case .interview: return .purple
            case .offer: return .green
            case .rejected: return .red
            case .ghosted: return .gray
            }
        }
    }
}

struct TodoItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var isCompleted: Bool = false
    var dueDate: Date? = nil
    var createdAt: Date = Date()
    var priority: Priority = .medium

    enum Priority: String, Codable, CaseIterable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"

        var color: Color {
            switch self {
            case .low: return .green
            case .medium: return .orange
            case .high: return .red
            }
        }

        var icon: String {
            switch self {
            case .low: return "arrow.down"
            case .medium: return "minus"
            case .high: return "arrow.up"
            }
        }
    }
}

struct LeetCodeSolution: Identifiable, Codable {
    var id = UUID()
    var questionNumber: Int
    var title: String
    var difficulty: Difficulty
    var tags: [String] = []
    var code: String = ""
    var language: String = "Swift"
    var notes: String = ""
    var solved: Bool = true
    var dateSolved: Date = Date()
    var leetcodeURL: String = ""

    enum Difficulty: String, Codable, CaseIterable {
        case easy = "Easy"
        case medium = "Medium"
        case hard = "Hard"

        var color: Color {
            switch self {
            case .easy: return .green
            case .medium: return .orange
            case .hard: return .red
            }
        }
    }
}

// MARK: - ViewModel

class AppViewModel: ObservableObject {
    @Published var activities: [Activity] = []
    @Published var jobs: [JobApplication] = []
    @Published var todos: [TodoItem] = []
    @Published var leetcodeSolutions: [LeetCodeSolution] = []

    init() { load() }

    // MARK: Activities
    func increment(_ activity: Activity, on date: Date) {
        let targetDay = Calendar.current.startOfDay(for: date)
        guard let index = activities.firstIndex(where: { $0.id == activity.id }) else { return }
        if let recordIndex = activities[index].history.firstIndex(where: {
            Calendar.current.isDate($0.date, inSameDayAs: targetDay)
        }) {
            activities[index].history[recordIndex].count += 1
        } else {
            activities[index].history.append(DailyRecord(date: targetDay, count: 1))
        }
        save()
    }

    func decrement(_ activity: Activity, on date: Date) {
        let targetDay = Calendar.current.startOfDay(for: date)
        guard let index = activities.firstIndex(where: { $0.id == activity.id }) else { return }
        if let recordIndex = activities[index].history.firstIndex(where: {
            Calendar.current.isDate($0.date, inSameDayAs: targetDay)
        }), activities[index].history[recordIndex].count > 0 {
            activities[index].history[recordIndex].count -= 1
            save()
        }
    }

    func count(for activity: Activity, on date: Date) -> Int {
        let targetDay = Calendar.current.startOfDay(for: date)
        return activity.history.first(where: {
            Calendar.current.isDate($0.date, inSameDayAs: targetDay)
        })?.count ?? 0
    }

    func setTarget(for activity: Activity, target: Int) {
        if let index = activities.firstIndex(where: { $0.id == activity.id }) {
            activities[index].target = target
            save()
        }
    }

    func addActivity(_ activity: Activity) {
        activities.append(activity)
        save()
    }

    func deleteActivity(at offsets: IndexSet) {
        activities.remove(atOffsets: offsets)
        save()
    }

    // MARK: Jobs
    func addJob(_ job: JobApplication) {
        jobs.append(job)
        save()
    }

    func updateJobStatus(_ job: JobApplication, status: JobApplication.JobStatus) {
        if let index = jobs.firstIndex(where: { $0.id == job.id }) {
            jobs[index].status = status
            save()
        }
    }

    func deleteJob(at offsets: IndexSet) {
        jobs.remove(atOffsets: offsets)
        save()
    }

    // MARK: Todos
    func addTodo(_ todo: TodoItem) {
        todos.append(todo)
        save()
    }

    func toggleTodo(_ todo: TodoItem) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].isCompleted.toggle()
            save()
        }
    }

    func deleteTodo(at offsets: IndexSet) {
        todos.remove(atOffsets: offsets)
        save()
    }

    // MARK: LeetCode
    func addSolution(_ solution: LeetCodeSolution) {
        leetcodeSolutions.append(solution)
        leetcodeSolutions.sort { $0.questionNumber < $1.questionNumber }
        save()
    }

    func updateSolution(_ solution: LeetCodeSolution) {
        if let index = leetcodeSolutions.firstIndex(where: { $0.id == solution.id }) {
            leetcodeSolutions[index] = solution
            save()
        }
    }

    func deleteSolution(at offsets: IndexSet) {
        leetcodeSolutions.remove(atOffsets: offsets)
        save()
    }

    // MARK: Persistence
    func save() {
        if let data = try? JSONEncoder().encode(activities) {
            UserDefaults.standard.set(data, forKey: "activities_v2")
        }
        if let data = try? JSONEncoder().encode(jobs) {
            UserDefaults.standard.set(data, forKey: "jobs")
        }
        if let data = try? JSONEncoder().encode(todos) {
            UserDefaults.standard.set(data, forKey: "todos")
        }
        if let data = try? JSONEncoder().encode(leetcodeSolutions) {
            UserDefaults.standard.set(data, forKey: "leetcode")
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: "activities_v2"),
           let decoded = try? JSONDecoder().decode([Activity].self, from: data) {
            activities = decoded
        } else {
            // Migrate from old key or use defaults
            if let data = UserDefaults.standard.data(forKey: "activities"),
               let decoded = try? JSONDecoder().decode([Activity].self, from: data) {
                // Migrate old activities
                activities = decoded.map { old in
                    var a = old
                    switch old.name {
                    case "LeetCode": a.emoji = "💻"; a.colorHex = "blue"
                    case "Job Apps": a.emoji = "📄"; a.colorHex = "pink"
                    case "Interviews": a.emoji = "😩"; a.colorHex = "purple"
                    default: break
                    }
                    return a
                }
            } else {
                activities = [
                    Activity(name: "LeetCode", emoji: "💻", colorHex: "blue"),
                    Activity(name: "Job Apps", emoji: "📄", colorHex: "pink"),
                    Activity(name: "Interviews", emoji: "😩", colorHex: "purple"),
                ]
            }
        }

        if let data = UserDefaults.standard.data(forKey: "jobs"),
           let decoded = try? JSONDecoder().decode([JobApplication].self, from: data) {
            jobs = decoded
        }

        if let data = UserDefaults.standard.data(forKey: "todos"),
           let decoded = try? JSONDecoder().decode([TodoItem].self, from: data) {
            todos = decoded
        }

        if let data = UserDefaults.standard.data(forKey: "leetcode"),
           let decoded = try? JSONDecoder().decode([LeetCodeSolution].self, from: data) {
            leetcodeSolutions = decoded
        }
    }
}

// MARK: - Activity Card

struct ActivityCard: View {
    let activity: Activity
    let selectedDate: Date
    @ObservedObject var viewModel: AppViewModel
    @State private var showTargetSheet = false
    @State private var newTarget = ""
    @State private var confettiCounter = 0
    @State private var didCelebrateToday = false

    var cardColor: Color {
        switch activity.colorHex {
        case "blue": return Color.blue.opacity(0.15)
        case "pink": return Color.pink.opacity(0.15)
        case "purple": return Color.purple.opacity(0.15)
        case "orange": return Color.orange.opacity(0.15)
        case "green": return Color.green.opacity(0.15)
        case "yellow": return Color.yellow.opacity(0.15)
        default: return Color.mint.opacity(0.15)
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 12) {
                Text("\(activity.emoji) \(activity.name)")
                    .font(.title3).bold().padding(.top, 4)

                Text("\(viewModel.count(for: activity, on: selectedDate))")
                    .font(.system(size: 40, weight: .bold, design: .rounded))

                Text(selectedDate, style: .date)
                    .font(.caption).foregroundColor(.gray)

                if let target = activity.target {
                    let current = viewModel.count(for: activity, on: selectedDate)
                    VStack(spacing: 4) {
                        ProgressView(value: Double(min(current, target)), total: Double(target))
                            .tint(current >= target ? .green : .blue)
                            .scaleEffect(y: 1.3)
                            .animation(.easeInOut, value: current)
                        Text("Target: \(target)")
                            .font(.caption2).foregroundColor(.gray)
                        if current >= target {
                            Text("Goal reached! 🥳")
                                .font(.caption2).foregroundColor(.green)
                        }
                    }
                    .padding(.horizontal)
                }

                HStack(spacing: 30) {
                    Button { viewModel.decrement(activity, on: selectedDate) } label: {
                        Text("–").font(.title)
                            .frame(width: 45, height: 45)
                            .background(Color.white.opacity(0.9))
                            .clipShape(Circle())
                            .shadow(color: .gray.opacity(0.15), radius: 3, x: 0, y: 2)
                    }
                    Button {
                        let before = viewModel.count(for: activity, on: selectedDate)
                        viewModel.increment(activity, on: selectedDate)
                        if let target = activity.target, before + 1 == target, !didCelebrateToday {
                            confettiCounter += 1
                            didCelebrateToday = true
                        }
                    } label: {
                        Text("+").font(.title)
                            .frame(width: 45, height: 45)
                            .background(Color.white.opacity(0.9))
                            .clipShape(Circle())
                            .shadow(color: .gray.opacity(0.15), radius: 3, x: 0, y: 2)
                    }
                }
                .padding(.top, 6)

                Button("Set Target 🎯") { showTargetSheet = true }
                    .font(.caption).foregroundColor(.blue).padding(.bottom, 6)
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(cardColor)
            .cornerRadius(20)
            .shadow(color: cardColor.opacity(0.4), radius: 4, x: 0, y: 3)
            .sheet(isPresented: $showTargetSheet) {
                VStack(spacing: 16) {
                    Text("Set Target for \(activity.name)").font(.headline)
                    TextField("Enter number", text: $newTarget).keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    Button("Save") {
                        if let val = Int(newTarget) {
                            viewModel.setTarget(for: activity, target: val)
                        }
                        showTargetSheet = false
                    }
                    .buttonStyle(.borderedProminent)
                    Button("Cancel", role: .cancel) { showTargetSheet = false }
                }
                .padding()
                .presentationDetents([.height(220)])
            }

            ConfettiCannon(trigger: $confettiCounter,
                           num: 25, colors: [.pink, .mint, .yellow, .purple],
                           radius: 200, repetitions: 1, repetitionInterval: 0.1)
        }
        .onChange(of: selectedDate) { didCelebrateToday = false }
    }
}

// MARK: - Add Activity Sheet

struct AddActivitySheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool

    @State private var name = ""
    @State private var selectedEmoji = "🌈"
    @State private var selectedColor = "mint"

    let emojis = ["🌈","💪","📚","🎯","🏃","🧘","💡","✍️","🎨","🎸","🍎","💤","🧹","🌿","🏋️"]
    let colors = ["mint","blue","pink","purple","orange","green","yellow"]

    var body: some View {
        NavigationView {
            Form {
                Section("Activity Name") {
                    TextField("e.g. Running, Reading…", text: $name)
                }
                Section("Emoji") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(emojis, id: \.self) { e in
                            Text(e)
                                .font(.title2)
                                .frame(width: 44, height: 44)
                                .background(selectedEmoji == e ? Color.blue.opacity(0.2) : Color.clear)
                                .cornerRadius(10)
                                .onTapGesture { selectedEmoji = e }
                        }
                    }
                    .padding(.vertical, 4)
                }
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 12) {
                        ForEach(colors, id: \.self) { c in
                            colorCircle(c)
                                .overlay(
                                    Circle().stroke(selectedColor == c ? Color.black.opacity(0.5) : Color.clear, lineWidth: 2)
                                )
                                .onTapGesture { selectedColor = c }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("New Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !name.isEmpty else { return }
                        viewModel.addActivity(Activity(name: name, emoji: selectedEmoji, colorHex: selectedColor))
                        isPresented = false
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    func colorCircle(_ colorHex: String) -> some View {
        let color: Color = {
            switch colorHex {
            case "blue": return .blue
            case "pink": return .pink
            case "purple": return .purple
            case "orange": return .orange
            case "green": return .green
            case "yellow": return .yellow
            default: return .mint
            }
        }()
        return Circle().fill(color).frame(width: 30, height: 30)
    }
}

// MARK: - Calendar View

struct CuteCalendarView: View {
    @Binding var selectedDate: Date
    private let calendar = Calendar.current
    private let days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
    @State private var currentMonth: Date = Date()

    var body: some View {
        let monthInterval = calendar.dateInterval(of: .month, for: currentMonth)!
        let daysInMonth = calendar.range(of: .day, in: .month, for: currentMonth)!.count
        let startWeekday = calendar.component(.weekday, from: monthInterval.start)

        VStack(spacing: 10) {
            HStack {
                Button {
                    withAnimation(.spring()) {
                        currentMonth = calendar.date(byAdding: .month, value: -1, to: currentMonth)!
                    }
                } label: {
                    Image(systemName: "chevron.left").font(.headline).foregroundColor(.pink)
                }
                Spacer()
                Text(currentMonth, format: .dateTime.month(.wide).year())
                    .font(.headline).bold()
                Spacer()
                Button {
                    withAnimation(.spring()) {
                        currentMonth = calendar.date(byAdding: .month, value: 1, to: currentMonth)!
                    }
                } label: {
                    Image(systemName: "chevron.right").font(.headline).foregroundColor(.pink)
                }
            }
            .padding(.bottom, 4)

            HStack {
                ForEach(days, id: \.self) { day in
                    Text(day).font(.caption2).foregroundColor(.gray).frame(maxWidth: .infinity)
                }
            }

            let totalCells = daysInMonth + startWeekday - 1
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                ForEach(0..<totalCells, id: \.self) { index in
                    if index < startWeekday - 1 {
                        Color.clear.frame(height: 32)
                    } else {
                        let day = index - startWeekday + 2
                        let date = calendar.date(byAdding: .day, value: day - 1, to: monthInterval.start)!
                        let isWeekend = calendar.isDateInWeekend(date)
                        let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                        let isToday = calendar.isDateInToday(date)

                        Text("\(day)")
                            .font(.system(size: 14, weight: .medium))
                            .frame(width: 32, height: 32)
                            .background(
                                Circle().fill(
                                    isSelected ? Color.pink :
                                    isToday ? Color.pink.opacity(0.35) :
                                    isWeekend ? Color.pink.opacity(0.15) :
                                    Color.blue.opacity(0.1)
                                )
                            )
                            .foregroundColor(isSelected ? .white : .primary)
                            .onTapGesture { selectedDate = date }
                    }
                }
            }
        }
        .onAppear { currentMonth = selectedDate }
        .padding()
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.9)).shadow(color: .gray.opacity(0.1), radius: 5))
        .padding(.horizontal)
    }
}

// MARK: - Tracker Tab

struct TrackerView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var selectedDate = Date()
    @State private var showAddActivity = false

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 4) {
                    Text("Hi Andrea 👋").font(.title2).bold()
                    Text("Track your progress one day at a time 💫")
                        .font(.subheadline).foregroundColor(.gray)
                }

                CuteCalendarView(selectedDate: $selectedDate)

                ForEach(viewModel.activities) { activity in
                    ActivityCard(activity: activity, selectedDate: selectedDate, viewModel: viewModel)
                        .padding(.horizontal)
                }

                Button {
                    showAddActivity = true
                } label: {
                    Label("Add Activity", systemImage: "plus.circle.fill")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.pink.gradient)
                        .cornerRadius(16)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .padding(.bottom, 70)
        }
        .sheet(isPresented: $showAddActivity) {
            AddActivitySheet(viewModel: viewModel, isPresented: $showAddActivity)
        }
    }
}

// MARK: - Content View

struct ContentView: View {
    @StateObject var viewModel = AppViewModel()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TrackerView(viewModel: viewModel)
                .tabItem {
                    Label("Tracker", systemImage: "calendar")
                }.tag(0)

            SummaryView(viewModel: viewModel)
                .tabItem {
                    Label("Summary", systemImage: "chart.bar.xaxis")
                }.tag(1)

            JobTrackerView(viewModel: viewModel)
                .tabItem {
                    Label("Jobs", systemImage: "briefcase")
                }.tag(2)

            TodoView(viewModel: viewModel)
                .tabItem {
                    Label("To-Do", systemImage: "checklist")
                }.tag(3)

            LeetCodeView(viewModel: viewModel)
                .tabItem {
                    Label("LeetCode", systemImage: "chevron.left.forwardslash.chevron.right")
                }.tag(4)
        }
        .accentColor(.pink)
        .background(Color(.systemGroupedBackground))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
