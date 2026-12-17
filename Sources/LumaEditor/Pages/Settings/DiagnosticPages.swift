import SwiftUI

struct StressTestPage: View {
    @EnvironmentObject private var toastCenter: LumaToastCenter
    @State private var isRunning = false
    @State private var result: StressTestResult?
    @State private var lastRun: Date?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("CPU + GPU performance check")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("Runs a short CPU workload and a bounded Metal compute workload. This is a capability snapshot, not a sustained thermal endurance test.")
                        .font(.system(size: 13))
                        .foregroundStyle(EditorPalette.muted)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .modifier(LumaGlassSurface(radius: 16))

                if let result {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("LATEST RESULTS")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.5)
                            .foregroundStyle(EditorPalette.muted)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            metric("CPU Benchmark", value: String(format: "%.2f ms", result.cpuMilliseconds), icon: "cpu")
                            metric("GPU Benchmark", value: result.gpuMilliseconds.map { String(format: "%.2f ms", $0) } ?? "Unavailable", icon: "gpu")
                            metric("Total Duration", value: String(format: "%.2f ms", result.totalMilliseconds), icon: "stopwatch")
                            metric("Metal Compute", value: result.gpuAvailable ? "Available" : "Unavailable", icon: "memorychip")
                        }
                        if let lastRun {
                            Text("Last run: \(lastRun.formatted(date: .abbreviated, time: .shortened))")
                                .font(.system(size: 11))
                                .foregroundStyle(EditorPalette.muted)
                        }
                    }
                    .padding(16)
                    .modifier(LumaGlassSurface(radius: 16))
                } else {
                    emptyResults
                }

                Button(action: runTest) {
                    HStack(spacing: 9) {
                        if isRunning { ProgressView().tint(.black) }
                        else { Image(systemName: "waveform.path.ecg") }
                        Text(isRunning ? "Running benchmark…" : "Run Stress Test")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(EditorPalette.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .disabled(isRunning)
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .navigationTitle("Stress Test")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { toastCenter.dismiss() }
    }

    private var emptyResults: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 25))
                .foregroundStyle(EditorPalette.accent)
            Text("No benchmark results yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(EditorPalette.foreground)
            Text("Run the test to populate the result panels.")
                .font(.system(size: 12))
                .foregroundStyle(EditorPalette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .modifier(LumaGlassSurface(radius: 16))
    }

    private func metric(_ title: String, value: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon)
                .font(.system(size: 17))
                .foregroundStyle(EditorPalette.accent)
            Text(LocalizedStringKey(title))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(EditorPalette.muted)
            Text(LocalizedStringKey(value))
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(EditorPalette.foreground)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, minHeight: 100, alignment: .leading)
        .padding(13)
        .background(EditorPalette.surface, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private func runTest() {
        guard !isRunning else { return }
        isRunning = true
        Task {
            let measured = await Task.detached(priority: .userInitiated) {
                DeviceDiagnostics.runStressTest()
            }.value
            result = measured
            lastRun = .now
            isRunning = false
            toastCenter.show("Stress test completed.", kind: .success)
        }
    }
}

struct StorageManagementPage: View {
    @EnvironmentObject private var toastCenter: LumaToastCenter
    @State private var entries = DeviceDiagnostics.storageEntries()
    @State private var isClearing = false

    private var appOwnedBytes: Int64 {
        entries.filter { [.documents, .applicationSupport, .caches, .temporary, .projectMetadata].contains($0.category) }
            .reduce(0) { $0 + $1.bytes }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("App storage")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(EditorPalette.muted)
                    Text(ByteCountFormatter.string(fromByteCount: appOwnedBytes, countStyle: .file))
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("Calculated from the app's accessible files and project metadata. Device capacity is shown separately.")
                        .font(.system(size: 12))
                        .foregroundStyle(EditorPalette.muted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(17)
                .modifier(LumaGlassSurface(radius: 16))

                VStack(alignment: .leading, spacing: 10) {
                    Text("STORAGE BREAKDOWN")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(EditorPalette.muted)
                    ForEach(entries) { entry in
                        storageRow(entry)
                    }
                }
                .padding(15)
                .modifier(LumaGlassSurface(radius: 16))

                VStack(alignment: .leading, spacing: 8) {
                    Text("Protected data")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(EditorPalette.foreground)
                    Text("Documents, Application Support, and project metadata are never included in cleanup. Only regenerable cache and temporary files can be cleared from this page.")
                        .font(.system(size: 12))
                        .foregroundStyle(EditorPalette.muted)
                }
                .padding(15)
                .modifier(LumaGlassSurface(radius: 16))
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .navigationTitle("Storage Management")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            toastCenter.dismiss()
            refresh()
        }
    }

    private func storageRow(_ entry: StorageEntry) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(LocalizedStringKey(entry.title))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(EditorPalette.foreground)
                    Text(LocalizedStringKey(entry.detail))
                        .font(.system(size: 10))
                        .foregroundStyle(EditorPalette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 5) {
                    Text(entry.formattedSize)
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(EditorPalette.foreground)
                    if entry.canClear {
                        Button("Clear") { clear(entry.category) }
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(EditorPalette.accent)
                            .disabled(isClearing)
                    } else {
                        Text("Protected")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(EditorPalette.muted)
                    }
                }
            }
            if entry.category != .deviceStorage {
                Divider().overlay(EditorPalette.line)
            }
        }
    }

    private func refresh() {
        Task {
            let updated = await Task.detached(priority: .utility) {
                DeviceDiagnostics.storageEntries()
            }.value
            entries = updated
        }
    }

    private func clear(_ category: StorageCategory) {
        guard !isClearing else { return }
        isClearing = true
        Task {
            do {
                let bytes = try await Task.detached(priority: .utility) {
                    try DeviceDiagnostics.clear(category)
                }.value
                refresh()
                toastCenter.show("Cleared \(ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)). Protected project data was kept.", kind: .success)
            } catch {
                toastCenter.show("Could not clear storage: \(error.localizedDescription)", kind: .error)
            }
            isClearing = false
        }
    }
}

struct DeviceInformationPage: View {
    @EnvironmentObject private var toastCenter: LumaToastCenter
    @State private var sections = DeviceDiagnostics.deviceSections()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 15) {
                ForEach(sections) { section in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(section.title.uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.5)
                            .foregroundStyle(EditorPalette.muted)
                        ForEach(section.rows) { row in
                            HStack(alignment: .top, spacing: 12) {
                                Text(LocalizedStringKey(row.title))
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(EditorPalette.muted)
                                Spacer(minLength: 8)
                                Text(LocalizedStringKey(row.value))
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundStyle(EditorPalette.foreground)
                                    .multilineTextAlignment(.trailing)
                                    .textSelection(.enabled)
                            }
                            if row.id != section.rows.last?.id {
                                Divider().overlay(EditorPalette.line)
                            }
                        }
                    }
                    .padding(15)
                    .modifier(LumaGlassSurface(radius: 15))
                }
                Button {
                    sections = DeviceDiagnostics.deviceSections()
                    toastCenter.show("Device information refreshed.", kind: .success)
                } label: {
                    Label("Refresh Information", systemImage: "arrow.clockwise")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(EditorPalette.accent)
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(EditorPalette.background.ignoresSafeArea())
        .navigationTitle("Device Information")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { toastCenter.dismiss() }
    }
}
