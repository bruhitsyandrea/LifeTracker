//
//  LeetCodeView.swift
//  LifeTracker
//
//  Created by Andrea Chen on 2026/5/5.
//
//
//  LeetCodeView.swift
//  LifeTracker
//

import SwiftUI

// MARK: - Main View

struct LeetCodeView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showAddSheet = false
    @State private var searchText = ""
    @State private var filterDifficulty: LeetCodeSolution.Difficulty? = nil
    @State private var filterTag: String? = nil

    var allTags: [String] {
        Array(Set(viewModel.leetcodeSolutions.flatMap(\.tags))).sorted()
    }

    var filtered: [LeetCodeSolution] {
        viewModel.leetcodeSolutions.filter { s in
            let matchesSearch = searchText.isEmpty
                || s.title.localizedCaseInsensitiveContains(searchText)
                || "\(s.questionNumber)".contains(searchText)
                || s.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            let matchesDiff = filterDifficulty == nil || s.difficulty == filterDifficulty
            let matchesTag = filterTag == nil || s.tags.contains(filterTag!)
            return matchesSearch && matchesDiff && matchesTag
        }
    }

    var statsBar: some View {
        HStack(spacing: 0) {
            ForEach(LeetCodeSolution.Difficulty.allCases, id: \.self) { diff in
                let count = viewModel.leetcodeSolutions.filter { $0.difficulty == diff }.count
                Button {
                    filterDifficulty = filterDifficulty == diff ? nil : diff
                } label: {
                    VStack(spacing: 2) {
                        Text("\(count)")
                            .font(.title3.bold())
                            .foregroundColor(diff.color)
                        Text(diff.rawValue)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(filterDifficulty == diff ? diff.color.opacity(0.15) : Color.clear)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if diff != .hard { Divider().frame(height: 30) }
            }
        }
        .background(Color(.systemBackground))
        .clipped()
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                statsBar

                Divider()

                // Tag filter strip
                if !allTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(allTags, id: \.self) { tag in
                                Button {
                                    filterTag = filterTag == tag ? nil : tag
                                } label: {
                                    Text(tag)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 10).padding(.vertical, 5)
                                        .background(filterTag == tag ? Color.blue : Color.blue.opacity(0.1))
                                        .foregroundColor(filterTag == tag ? .white : .blue)
                                        .cornerRadius(16)
                                }
                            }
                        }
                        .padding(.horizontal).padding(.vertical, 8)
                    }
                    .background(Color(.systemBackground))
                    Divider()
                }

                if filtered.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                            .font(.system(size: 48))
                            .foregroundColor(.gray.opacity(0.3))
                        Text(viewModel.leetcodeSolutions.isEmpty
                             ? "No solutions yet.\nTap + to log your first one!"
                             : "No results for this filter.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filtered) { solution in
                            NavigationLink(destination: LeetCodeDetailView(solution: solution, viewModel: viewModel)) {
                                LeetCodeRow(solution: solution)
                            }
                        }
                        .onDelete { offsets in
                            let ids = offsets.map { filtered[$0].id }
                            let mainOffsets = IndexSet(
                                viewModel.leetcodeSolutions.indices.filter { ids.contains(viewModel.leetcodeSolutions[$0].id) }
                            )
                            viewModel.deleteSolution(at: mainOffsets)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .searchable(text: $searchText, prompt: "Search by #, title, or tag")
            .navigationTitle("LeetCode 💻")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.pink)
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                AddLeetCodeSheet(viewModel: viewModel, isPresented: $showAddSheet)
            }
        }
    }
}

// MARK: - Row

struct LeetCodeRow: View {
    let solution: LeetCodeSolution

    var body: some View {
        HStack(spacing: 12) {
            // Question number badge
            Text("#\(solution.questionNumber)")
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(solution.difficulty.color)
                .cornerRadius(8)

            VStack(alignment: .leading, spacing: 3) {
                Text(solution.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text(solution.language)
                        .font(.caption2)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Color.purple.opacity(0.12))
                        .foregroundColor(.purple)
                        .cornerRadius(6)

                    ForEach(solution.tags.prefix(2), id: \.self) { tag in
                        Text(tag)
                            .font(.caption2)
                            .padding(.horizontal, 6).padding(.vertical, 2)
                            .background(Color.blue.opacity(0.1))
                            .foregroundColor(.blue)
                            .cornerRadius(6)
                    }
                    if solution.tags.count > 2 {
                        Text("+\(solution.tags.count - 2)")
                            .font(.caption2).foregroundColor(.secondary)
                    }
                }
            }

            Spacer()

            Text(solution.dateSolved, style: .date)
                .font(.caption2)
                .foregroundColor(.gray)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Detail View

struct LeetCodeDetailView: View {
    let solution: LeetCodeSolution
    @ObservedObject var viewModel: AppViewModel
    @State private var showEditSheet = false
    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Header card
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("#\(solution.questionNumber)")
                            .font(.caption.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(solution.difficulty.color)
                            .cornerRadius(10)

                        Text(solution.difficulty.rawValue)
                            .font(.caption.bold())
                            .foregroundColor(solution.difficulty.color)

                        Spacer()

                        Text(solution.dateSolved, style: .date)
                            .font(.caption).foregroundColor(.gray)
                    }

                    Text(solution.title)
                        .font(.title2.bold())

                    // Tags
                    if !solution.tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(solution.tags, id: \.self) { tag in
                                    Text(tag)
                                        .font(.caption)
                                        .padding(.horizontal, 10).padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.1))
                                        .foregroundColor(.blue)
                                        .cornerRadius(12)
                                }
                            }
                        }
                    }

                    // LeetCode link
                    if !solution.leetcodeURL.isEmpty, let url = URL(string: solution.leetcodeURL) {
                        Link(destination: url) {
                            Label("Open on LeetCode", systemImage: "arrow.up.right.square")
                                .font(.caption.bold())
                                .foregroundColor(.orange)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)

                // Code block
                if !solution.code.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        // Code header bar
                        HStack {
                            Label(solution.language, systemImage: "chevron.left.forwardslash.chevron.right")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = solution.code
                                withAnimation { copied = true }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                    withAnimation { copied = false }
                                }
                            } label: {
                                Label(copied ? "Copied!" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                                    .font(.caption.bold())
                                    .foregroundColor(copied ? .green : .white.opacity(0.8))
                            }
                        }
                        .padding(.horizontal, 14).padding(.vertical, 10)
                        .background(Color(red: 0.15, green: 0.15, blue: 0.2))

                        // Code text
                        ScrollView(.horizontal, showsIndicators: true) {
                            Text(solution.code)
                                .font(.system(.footnote, design: .monospaced))
                                .foregroundColor(Color(red: 0.85, green: 0.95, blue: 0.85))
                                .padding(14)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .textSelection(.enabled)
                        }
                        .background(Color(red: 0.1, green: 0.1, blue: 0.15))
                    }
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
                }

                // Notes
                if !solution.notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Notes", systemImage: "note.text")
                            .font(.headline)
                        Text(solution.notes)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .textSelection(.enabled)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                }

                Spacer(minLength: 30)
            }
            .padding()
            .padding(.bottom, 60)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(solution.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") { showEditSheet = true }
                    .foregroundColor(.pink)
            }
        }
        .sheet(isPresented: $showEditSheet) {
            EditLeetCodeSheet(solution: solution, viewModel: viewModel, isPresented: $showEditSheet)
        }
    }
}

// MARK: - Add Sheet

struct AddLeetCodeSheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool

    @State private var questionNumber = ""
    @State private var title = ""
    @State private var difficulty: LeetCodeSolution.Difficulty = .medium
    @State private var language = "Swift"
    @State private var code = ""
    @State private var notes = ""
    @State private var tagInput = ""
    @State private var tags: [String] = []
    @State private var dateSolved = Date()
    @State private var leetcodeURL = ""

    let languages = ["Swift", "Python", "Java", "C++", "JavaScript", "TypeScript", "Go", "Kotlin", "Rust", "Other"]

    var body: some View {
        NavigationView {
            Form {
                Section("Question") {
                    HStack {
                        Text("#")
                            .foregroundColor(.secondary)
                        TextField("Number", text: $questionNumber)
                            .keyboardType(.numberPad)
                    }
                    TextField("Title", text: $title)

                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(LeetCodeSolution.Difficulty.allCases, id: \.self) { d in
                            Text(d.rawValue).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)

                    DatePicker("Date Solved", selection: $dateSolved, displayedComponents: .date)

                    TextField("LeetCode URL (optional)", text: $leetcodeURL)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }

                Section("Tags (e.g. Array, DP, BFS)") {
                    HStack {
                        TextField("Add tag", text: $tagInput)
                            .autocapitalization(.words)
                        Button("Add") {
                            let trimmed = tagInput.trimmingCharacters(in: .whitespaces)
                            if !trimmed.isEmpty && !tags.contains(trimmed) {
                                tags.append(trimmed)
                            }
                            tagInput = ""
                        }
                        .disabled(tagInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }

                    if !tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(tags, id: \.self) { tag in
                                    HStack(spacing: 4) {
                                        Text(tag).font(.caption)
                                        Button {
                                            tags.removeAll { $0 == tag }
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                }

                Section("Language & Code") {
                    Picker("Language", selection: $language) {
                        ForEach(languages, id: \.self) { Text($0).tag($0) }
                    }

                    ZStack(alignment: .topLeading) {
                        if code.isEmpty {
                            Text("Paste your solution here…")
                                .foregroundColor(Color(.placeholderText))
                                .font(.system(.footnote, design: .monospaced))
                                .padding(.top, 8)
                                .padding(.leading, 4)
                        }
                        TextEditor(text: $code)
                            .font(.system(.footnote, design: .monospaced))
                            .frame(minHeight: 160)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                    }
                }

                Section("Notes / Approach (Optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("Log Solution")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !title.isEmpty, let num = Int(questionNumber) else { return }
                        viewModel.addSolution(LeetCodeSolution(
                            questionNumber: num,
                            title: title,
                            difficulty: difficulty,
                            tags: tags,
                            code: code,
                            language: language,
                            notes: notes,
                            dateSolved: dateSolved,
                            leetcodeURL: leetcodeURL
                        ))
                        isPresented = false
                    }
                    .disabled(title.isEmpty || questionNumber.isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Sheet

struct EditLeetCodeSheet: View {
    let solution: LeetCodeSolution
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool

    @State private var questionNumber: String
    @State private var title: String
    @State private var difficulty: LeetCodeSolution.Difficulty
    @State private var language: String
    @State private var code: String
    @State private var notes: String
    @State private var tagInput = ""
    @State private var tags: [String]
    @State private var dateSolved: Date
    @State private var leetcodeURL: String

    let languages = ["Swift", "Python", "Java", "C++", "JavaScript", "TypeScript", "Go", "Kotlin", "Rust", "Other"]

    init(solution: LeetCodeSolution, viewModel: AppViewModel, isPresented: Binding<Bool>) {
        self.solution = solution
        self.viewModel = viewModel
        self._isPresented = isPresented
        _questionNumber = State(initialValue: "\(solution.questionNumber)")
        _title = State(initialValue: solution.title)
        _difficulty = State(initialValue: solution.difficulty)
        _language = State(initialValue: solution.language)
        _code = State(initialValue: solution.code)
        _notes = State(initialValue: solution.notes)
        _tags = State(initialValue: solution.tags)
        _dateSolved = State(initialValue: solution.dateSolved)
        _leetcodeURL = State(initialValue: solution.leetcodeURL)
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Question") {
                    HStack {
                        Text("#").foregroundColor(.secondary)
                        TextField("Number", text: $questionNumber).keyboardType(.numberPad)
                    }
                    TextField("Title", text: $title)
                    Picker("Difficulty", selection: $difficulty) {
                        ForEach(LeetCodeSolution.Difficulty.allCases, id: \.self) { d in
                            Text(d.rawValue).tag(d)
                        }
                    }
                    .pickerStyle(.segmented)
                    DatePicker("Date Solved", selection: $dateSolved, displayedComponents: .date)
                    TextField("LeetCode URL (optional)", text: $leetcodeURL)
                        .keyboardType(.URL).autocapitalization(.none).autocorrectionDisabled()
                }

                Section("Tags") {
                    HStack {
                        TextField("Add tag", text: $tagInput).autocapitalization(.words)
                        Button("Add") {
                            let t = tagInput.trimmingCharacters(in: .whitespaces)
                            if !t.isEmpty && !tags.contains(t) { tags.append(t) }
                            tagInput = ""
                        }
                        .disabled(tagInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    if !tags.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(tags, id: \.self) { tag in
                                    HStack(spacing: 4) {
                                        Text(tag).font(.caption)
                                        Button { tags.removeAll { $0 == tag } } label: {
                                            Image(systemName: "xmark.circle.fill").font(.caption).foregroundColor(.gray)
                                        }
                                    }
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(10)
                                }
                            }
                        }
                    }
                }

                Section("Language & Code") {
                    Picker("Language", selection: $language) {
                        ForEach(languages, id: \.self) { Text($0).tag($0) }
                    }
                    TextEditor(text: $code)
                        .font(.system(.footnote, design: .monospaced))
                        .frame(minHeight: 160)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }

                Section("Notes / Approach") {
                    TextEditor(text: $notes).frame(minHeight: 80)
                }
            }
            .navigationTitle("Edit Solution")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard !title.isEmpty, let num = Int(questionNumber) else { return }
                        var updated = solution
                        updated.questionNumber = num
                        updated.title = title
                        updated.difficulty = difficulty
                        updated.language = language
                        updated.code = code
                        updated.notes = notes
                        updated.tags = tags
                        updated.dateSolved = dateSolved
                        updated.leetcodeURL = leetcodeURL
                        viewModel.updateSolution(updated)
                        isPresented = false
                    }
                    .disabled(title.isEmpty || questionNumber.isEmpty)
                }
            }
        }
    }
}
