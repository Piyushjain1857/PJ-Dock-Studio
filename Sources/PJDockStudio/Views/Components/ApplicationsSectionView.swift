import SwiftUI

struct ApplicationsSectionView: View {
    @Bindable var appState: AppState

    private var filteredApps: [AppInfo] {
        appState.catalog.filteredApps(recentIDs: appState.settings.recentAppIDs)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            toolbar

            if let errorMessage = appState.launcher.lastErrorMessage {
                HStack(spacing: 10) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text(errorMessage)
                        .font(.system(size: 12.5))
                    Spacer()
                    Button("Dismiss") {
                        appState.launcher.lastErrorMessage = nil
                    }
                    .buttonStyle(.borderless)
                }
                .padding(12)
                .background(Color.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }

            if appState.catalog.isScanning && appState.catalog.apps.isEmpty {
                HStack(spacing: 10) {
                    ProgressView()
                        .controlSize(.small)
                    Text("Discovering applications in /Applications, Utilities, and System...")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else if filteredApps.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 24))
                        .foregroundStyle(.tertiary)
                    Text("No matching applications")
                        .font(.system(size: 14, weight: .semibold))
                    Text(emptyStateSubtitle)
                        .font(.system(size: 12.5))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, minHeight: 180)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(filteredApps) { app in
                        applicationRow(for: app)
                    }
                }
            }
        }
    }

    private var emptyStateSubtitle: String {
        switch appState.catalog.activeFilter {
        case .recent:
            return "Launch any application from PJ Dock Studio to populate your recent list."
        case .running:
            return "No discovered applications match your search among currently running apps."
        case .all:
            return "Try a different search query or refresh the application catalog."
        }
    }

    private var toolbar: some View {
        @Bindable var catalog = appState.catalog
        return HStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search name, bundle ID, or category", text: $catalog.searchText)
                    .textFieldStyle(.plain)
                if !catalog.searchText.isEmpty {
                    Button {
                        catalog.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
            )

            Picker("Filter", selection: $catalog.activeFilter) {
                ForEach(AppCatalogFilter.allCases) { filter in
                    Text(filter.rawValue).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 220)

            Button {
                appState.refreshApplications()
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
            }
            .disabled(appState.catalog.isScanning)
        }
    }

    private func applicationRow(for app: AppInfo) -> some View {
        let isRunning = appState.catalog.isRunning(app)

        return HStack(spacing: 12) {
            Image(nsImage: app.icon)
                .resizable()
                .interpolation(.high)
                .frame(width: 38, height: 38)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(app.name)
                        .font(.system(size: 13.5, weight: .semibold))
                        .lineLimit(1)

                    if isRunning {
                        Text("Running")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.green)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(Color.green.opacity(0.14), in: Capsule())
                    }

                    if let category = app.category {
                        Text(category)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1.5)
                            .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                }

                HStack(spacing: 8) {
                    Text(app.bundleIdentifier)
                        .lineLimit(1)
                    if let version = app.version {
                        Text("· v\(version)")
                    }
                    Text("· \(app.sourceLocation.rawValue)")
                }
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 8) {
                Button("Finder") {
                    appState.launcher.revealInFinder(app)
                }
                .controlSize(.small)

                if isRunning && !app.isFinder {
                    Button("Quit") {
                        appState.launcher.quit(app)
                    }
                    .controlSize(.small)
                }

                Button(isRunning ? "Activate" : "Open") {
                    appState.launchApp(app)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
        )
    }
}
