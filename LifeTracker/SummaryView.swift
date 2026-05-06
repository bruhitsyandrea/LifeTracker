//
//  SummaryView.swift
//  LifeTracker
//
//  Created by Andrea Chen on 2025/10/18.
//
//
//  SummaryView.swift
//  LifeTracker
//

import SwiftUI

struct SummaryView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var selectedDate = Date()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Month/week picker
                    DatePicker("Select Date", selection: $selectedDate, displayedComponents: [.date])
                        .datePickerStyle(.compact)
                        .padding(.horizontal)
                        .padding(.top, 8)

                    // Quick stats row
                    HStack(spacing: 12) {
                        StatPill(
                            label: "Activities",
                            value: "\(viewModel.activities.count)",
                            color: .blue
                        )
                        StatPill(
                            label: "Jobs Tracked",
                            value: "\(viewModel.jobs.count)",
                            color: .purple
                        )
                        StatPill(
                            label: "Todos Done",
                            value: "\(viewModel.todos.filter(\.isCompleted).count)/\(viewModel.todos.count)",
                            color: .green
                        )
                    }
                    .padding(.horizontal)

                    if viewModel.activities.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "chart.bar.xaxis")
                                .font(.system(size: 44))
                                .foregroundColor(.gray.opacity(0.4))
                            Text("No activities yet.\nAdd some in the Tracker tab!")
                                .multilineTextAlignment(.center)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 40)
                    } else {
                        ForEach(viewModel.activities) { activity in
                            ActivitySummaryCard(activity: activity, viewModel: viewModel, selectedDate: selectedDate)
                                .padding(.horizontal)
                        }
                    }

                    Spacer(minLength: 30)
                }
                .padding(.bottom, 80)
            }
            .navigationTitle("Summary")
            .background(Color(.systemGroupedBackground))
        }
    }
}

struct ActivitySummaryCard: View {
    let activity: Activity
    @ObservedObject var viewModel: AppViewModel
    let selectedDate: Date

    var totalAllTime: Int { activity.history.reduce(0) { $0 + $1.count } }
    var totalMonth: Int {
        let cal = Calendar.current
        return activity.history.filter {
            cal.isDate($0.date, equalTo: selectedDate, toGranularity: .month)
        }.reduce(0) { $0 + $1.count }
    }
    var totalWeek: Int {
        let cal = Calendar.current
        return activity.history.filter {
            cal.isDate($0.date, equalTo: selectedDate, toGranularity: .weekOfYear)
        }.reduce(0) { $0 + $1.count }
    }
    var streak: Int {
        let cal = Calendar.current
        var date = cal.startOfDay(for: Date())
        var count = 0
        while true {
            let hasRecord = activity.history.contains {
                cal.isDate($0.date, inSameDayAs: date) && $0.count > 0
            }
            if hasRecord { count += 1 } else { break }
            guard let prev = cal.date(byAdding: .day, value: -1, to: date) else { break }
            date = prev
        }
        return count
    }

    var cardColor: Color {
        switch activity.colorHex {
        case "blue": return .blue
        case "pink": return .pink
        case "purple": return .purple
        case "orange": return .orange
        case "green": return .green
        case "yellow": return .yellow
        default: return .mint
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(activity.emoji) \(activity.name)")
                    .font(.title3).bold()
                Spacer()
                if streak > 0 {
                    Label("\(streak)d streak", systemImage: "flame.fill")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(8)
                }
            }

            HStack(spacing: 0) {
                StatBox(label: "This Week", value: "\(totalWeek)", color: cardColor)
                Divider().frame(height: 40)
                StatBox(label: "This Month", value: "\(totalMonth)", color: cardColor)
                Divider().frame(height: 40)
                StatBox(label: "All Time", value: "\(totalAllTime)", color: cardColor)
            }
            .background(Color(.systemBackground))
            .cornerRadius(10)

            if let target = activity.target, target > 0 {
                let todayCount = viewModel.count(for: activity, on: Date())
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Today's Goal").font(.caption).foregroundColor(.secondary)
                        Spacer()
                        Text("\(todayCount) / \(target)").font(.caption.bold())
                    }
                    ProgressView(value: Double(min(todayCount, target)), total: Double(target))
                        .tint(todayCount >= target ? .green : cardColor)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct StatBox: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.title2.bold()).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

struct StatPill: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.bold()).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}
