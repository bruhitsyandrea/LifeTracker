//
//  JobTrackerView.swift
//  LifeTracker
//
//  Created by Andrea Chen on 2026/5/5.
//
//
//  JobTrackerView.swift
//  LifeTracker
//

import SwiftUI

struct JobTrackerView: View {
    @ObservedObject var viewModel: AppViewModel
    @State private var showAddJob = false
    @State private var filterStatus: JobApplication.JobStatus? = nil

    var filteredJobs: [JobApplication] {
        if let status = filterStatus {
            return viewModel.jobs.filter { $0.status == status }
        }
        return viewModel.jobs
    }

    var statusCounts: [JobApplication.JobStatus: Int] {
        Dictionary(grouping: viewModel.jobs, by: \.status).mapValues(\.count)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Status filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(label: "All (\(viewModel.jobs.count))", isSelected: filterStatus == nil, color: .blue) {
                            filterStatus = nil
                        }
                        ForEach(JobApplication.JobStatus.allCases, id: \.self) { status in
                            let count = statusCounts[status] ?? 0
                            if count > 0 {
                                FilterChip(
                                    label: "\(status.rawValue) (\(count))",
                                    isSelected: filterStatus == status,
                                    color: status.color
                                ) {
                                    filterStatus = filterStatus == status ? nil : status
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                }
                .background(Color(.systemBackground))

                Divider()

                if filteredJobs.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "briefcase")
                            .font(.system(size: 52))
                            .foregroundColor(.gray.opacity(0.3))
                        Text(viewModel.jobs.isEmpty ? "No applications yet.\nTap + to add one!" : "No results for this filter.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredJobs) { job in
                            JobRow(job: job, viewModel: viewModel)
                        }
                        .onDelete { offsets in
                            // Map filtered indices back to main array
                            let idsToDelete = offsets.map { filteredJobs[$0].id }
                            let mainOffsets = IndexSet(
                                viewModel.jobs.indices.filter { idsToDelete.contains(viewModel.jobs[$0].id) }
                            )
                            viewModel.deleteJob(at: mainOffsets)
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Job Tracker 💼")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showAddJob = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(.pink)
                    }
                }
            }
            .sheet(isPresented: $showAddJob) {
                AddJobSheet(viewModel: viewModel, isPresented: $showAddJob)
            }
        }
    }
}

struct JobRow: View {
    let job: JobApplication
    @ObservedObject var viewModel: AppViewModel
    @State private var showDetail = false

    var body: some View {
        Button { showDetail = true } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(job.company).font(.headline)
                    Text(job.role).font(.subheadline).foregroundColor(.secondary)
                    Text(job.appliedDate, style: .date).font(.caption).foregroundColor(.gray)
                }
                Spacer()
                Text(job.status.rawValue)
                    .font(.caption.bold())
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(job.status.color.opacity(0.15))
                    .foregroundColor(job.status.color)
                    .cornerRadius(8)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            JobDetailSheet(job: job, viewModel: viewModel, isPresented: $showDetail)
        }
    }
}

struct JobDetailSheet: View {
    let job: JobApplication
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool
    @State private var showFullDescription = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    LabeledContent("Company", value: job.company)
                    LabeledContent("Role", value: job.role)
                    LabeledContent("Applied", value: job.appliedDate.formatted(date: .long, time: .omitted))
                }

                Section("Status") {
                    ForEach(JobApplication.JobStatus.allCases, id: \.self) { status in
                        HStack {
                            Text(status.rawValue)
                            Spacer()
                            if job.status == status {
                                Image(systemName: "checkmark").foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.updateJobStatus(job, status: status)
                            isPresented = false
                        }
                    }
                }

                if !job.jobLink.isEmpty, let url = URL(string: job.jobLink) {
                    Section("Job Link") {
                        Link(destination: url) {
                            HStack {
                                Image(systemName: "link")
                                    .foregroundColor(.blue)
                                Text(job.jobLink)
                                    .foregroundColor(.blue)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Spacer()
                                Image(systemName: "arrow.up.right.square")
                                    .font(.caption)
                                    .foregroundColor(.blue)
                            }
                        }
                    }
                }

                if !job.jobDescription.isEmpty {
                    Section("Job Description") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(job.jobDescription)
                                .foregroundColor(.secondary)
                                .lineLimit(showFullDescription ? nil : 6)
                                .animation(.easeInOut, value: showFullDescription)

                            if job.jobDescription.count > 200 {
                                Button(showFullDescription ? "Show less" : "Show more") {
                                    showFullDescription.toggle()
                                }
                                .font(.caption)
                                .foregroundColor(.blue)
                            }
                        }
                    }
                }

                if !job.notes.isEmpty {
                    Section("Notes") {
                        Text(job.notes).foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(job.company)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { isPresented = false }
                }
            }
        }
    }
}

struct AddJobSheet: View {
    @ObservedObject var viewModel: AppViewModel
    @Binding var isPresented: Bool

    @State private var company = ""
    @State private var role = ""
    @State private var status: JobApplication.JobStatus = .applied
    @State private var appliedDate = Date()
    @State private var jobLink = ""
    @State private var jobDescription = ""
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Company Details") {
                    TextField("Company Name", text: $company)
                    TextField("Role / Position", text: $role)
                }
                Section("Application Info") {
                    DatePicker("Applied Date", selection: $appliedDate, displayedComponents: .date)
                    Picker("Status", selection: $status) {
                        ForEach(JobApplication.JobStatus.allCases, id: \.self) { s in
                            Text(s.rawValue).tag(s)
                        }
                    }
                }
                Section("Job Link (Optional)") {
                    TextField("https://...", text: $jobLink)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }
                Section("Job Description (Optional)") {
                    TextEditor(text: $jobDescription)
                        .frame(minHeight: 120)
                }
                Section("Notes (Optional)") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                }
            }
            .navigationTitle("Add Job Application")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard !company.isEmpty, !role.isEmpty else { return }
                        viewModel.addJob(JobApplication(
                            company: company, role: role,
                            status: status, appliedDate: appliedDate, notes: notes,
                            jobLink: jobLink, jobDescription: jobDescription
                        ))
                        isPresented = false
                    }
                    .disabled(company.isEmpty || role.isEmpty)
                }
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.bold())
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(isSelected ? color : color.opacity(0.12))
                .foregroundColor(isSelected ? .white : color)
                .cornerRadius(20)
        }
    }
}
