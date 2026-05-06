//
//  TodoView.swift
//  LifeTracker
//
//  Created by Andrea Chen on 2026/5/5.
//

//
//  TodoView.swift
//  LifeTracker
//

import SwiftUI

struct TodoView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showAddTodo = false
    @State private var showCompleted = false

    var pendingTodos: [TodoItem] {
        viewModel.todos
            .filter { !$0.isCompleted }
            .sorted { a, b in
                // Sort: high priority first, then by due date
                if a.priority != b.priority {
                    let order: [TodoItem.Priority] = [.high, .medium, .low]
                    return (order.firstIndex(of: a.priority) ?? 1) < (order.firstIndex(of: b.priority) ?? 1)
                }
                if let da = a.dueDate, let db = b.dueDate { return da < db }
                if a.dueDate != nil { return true }
                return false
            }
    }

    var completedTodos: [TodoItem] {
        viewModel.todos.filter(\.isCompleted)
    }

    var body: some View {
        NavigationView {
            List {
                if pendingTodos.isEmpty && completedTodos.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checklist")
                            .font(.system(size: 52))
                            .foregroundColor(.gray.opacity(0.3))
                        Text("No tasks yet!\nTap + to add one.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .listRowBackground(Color.clear)
                } else {
                    if !pendingTodos.isEmpty {
                        Section("To Do (\(pendingTodos.count))") {
                            ForEach(pendingTodos) { todo in
                                TodoRow(todo: todo, viewModel: viewModel)
                            }
                            .onDelete { offsets in
                                let ids = offsets.map { pendingTodos[$0].id }
                                let mainOffsets = IndexSet(
                                    viewModel.todos.indices.filter { ids.contains(viewModel.todos[$0].id) }
                                )
                                viewModel.deleteTodo(at: mainOffsets)
                            }
                        }
                    }

                    if !completedTodos.isEmpty {
                        Section {
                            Button {
                                withAnimation { showCompleted.toggle() }
                            } label: {
                                HStack {
                                    Text("Completed (\(completedTodos.count))")
                                        .font(.subheadline).foregroundColor(.secondary)
                                    Spacer()
                                    Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                        .font(.caption).foregroundColor(.secondary)
                                }
                            }
                            .buttonStyle(.plain)

                            if showCompleted {
                                ForEach(completedTodos) { todo in
                                    TodoRow(todo: todo, viewModel: viewModel)
                                }
                                .onDelete { offsets in
                                    let ids = offsets.map { completedTodos[$0].id }
                                    let mainOffsets = IndexSet(
                                        viewModel.todos.indices.filter { ids.contains(viewModel.todos[$0].id) }
                                    )
                                    viewModel.deleteTodo(at: mainOffsets)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("To-Do ✅")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddTodo = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.pink)
                    }
                }
            }
            .sheet(isPresented: $showAddTodo) {
                AddTodoSheet(viewModel: viewModel, isPresented: $showAddTodo)
            }
        }
    }
}

struct TodoRow: View {
    let todo: TodoItem
    @ObservedObject var viewModel: AppViewModel

    var isOverdue: Bool {
        guard let due = todo.dueDate, !todo.isCompleted else { return false }
        return due < Calendar.current.startOfDay(for: Date())
    }

    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button {
                withAnimation(.spring(response: 0.3)) {
                    viewModel.toggleTodo(todo)
                }
            } label: {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(todo.isCompleted ? .green : .gray.opacity(0.5))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(todo.title)
                    .font(.body)
                    .strikethrough(todo.isCompleted)
                    .foregroundColor(todo.isCompleted ? .secondary : .primary)

                HStack(spacing: 6) {
                    // Priority badge
                    Label(todo.priority.rawValue, systemImage: todo.priority.icon)
                        .font(.caption2)
                        .foregroundColor(todo.priority.color)

                    if let due = todo.dueDate {
                        Label(due.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                            .font(.caption2)
                            .foregroundColor(isOverdue ? .red : .secondary)
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct AddTodoSheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool

    @State private var title = ""
    @State private var priority: TodoItem.Priority = .medium
    @State private var hasDueDate = false
    @State private var dueDate = Date()

    var body: some View {
        NavigationView {
            Form {
                Section("Task") {
                    TextField("What do you need to do?", text: $title)
                }

                Section("Priority") {
                    Picker("Priority", selection: $priority) {
                        ForEach(TodoItem.Priority.allCases, id: \.self) { p in
                            Label(p.rawValue, systemImage: p.icon).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Toggle("Due Date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("", selection: $dueDate, displayedComponents: .date)
                            .datePickerStyle(.graphical)
                    }
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !title.isEmpty else { return }
                        viewModel.addTodo(TodoItem(
                            title: title,
                            dueDate: hasDueDate ? dueDate : nil,
                            priority: priority
                        ))
                        isPresented = false
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
}
