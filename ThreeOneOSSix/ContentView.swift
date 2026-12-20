import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var licenseManager: LicenseManager
    @EnvironmentObject private var patchStore: PatchProjectStore
    @State private var selectedGame: FreeFireSection?
    @State private var selectedAssetID: Int?
    @State private var patchOperationAssetID: Int?
    @State private var patchMessage = ""
    @State private var showAbout = false

    private let games: [FreeFireSection] = [
        FreeFireSection(title: "FREE FIRE", subtitle: "STANDARD EDITION", imageName: "FreeFireLogo", mode: "FF_NORMAL"),
        FreeFireSection(title: "FREE FIRE MAX", subtitle: "MAX EDITION", imageName: "FreeFireMaxLogo", mode: "FF_MAX"),
        FreeFireSection(title: "FREE FIRE INDIA", subtitle: "INDIA EDITION", imageName: "FreeFireIndiaLogo", mode: "FF_INDIA")
    ]

    var body: some View {
        ZStack {
            Image("ATHLoginBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Color.black.opacity(0.16)
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 42)

                    Image("ATHExternalLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 78, height: 78)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1)
                        }
                        .shadow(color: Color.black.opacity(0.10), radius: 18, y: 8)

                    Text("ATH EXTERNAL")
                        .font(.system(size: 29, weight: .black, design: .monospaced))
                        .tracking(2.2)
                        .foregroundStyle(Color.white)
                        .padding(.top, 14)

                    Text("SELECT YOUR GAME")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(2.0)
                        .foregroundStyle(Color.white.opacity(0.78))
                        .padding(.top, 8)

                    VStack(spacing: 14) {
                        ForEach(games) { game in
                            VStack(spacing: 9) {
                                Button {
                                    selectedAssetID = nil
                                    selectedGame = selectedGame?.mode == game.mode ? nil : game
                                } label: {
                                    HStack(spacing: 16) {
                                        Image(game.imageName).resizable().scaledToFill().frame(width: 48, height: 48).clipShape(Circle()).overlay { Circle().stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.55), lineWidth: 1) }
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(game.title).font(.system(size: 17, weight: .bold, design: .rounded)).tracking(0.6).foregroundStyle(Color.black)
                                            Text(game.subtitle).font(.system(size: 10, weight: .semibold, design: .monospaced)).tracking(1.1).foregroundStyle(Color.black.opacity(0.48))
                                        }
                                        Spacer()
                                        Image(systemName: selectedGame?.mode == game.mode ? "chevron.down" : "chevron.right").font(.system(size: 14, weight: .bold)).foregroundStyle(Color.black.opacity(0.55))
                                    }
                                    .padding(.horizontal, 18).frame(height: 78).background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous)).overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1.2) }.shadow(color: Color.black.opacity(0.08), radius: 15, y: 7)
                                }.buttonStyle(.plain)

                                if selectedGame?.mode == game.mode {
                                    let assets = licenseManager.externalAssets[game.mode] ?? []
                                    if assets.isEmpty {
                                        Text("No live files yet").font(.system(size: 11, weight: .medium, design: .monospaced)).foregroundStyle(Color.white.opacity(0.72)).frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 8)
                                    } else {
                                        ForEach(assets) { asset in
                                            liveAssetRow(asset)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 34)

                    Button { showAbout = true } label: {
                        HStack(spacing: 14) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundStyle(Color(red: 0.20, green: 0.56, blue: 0.34))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("ABOUT ATH EXTERNAL")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(Color.black)
                                Text("Developer, activation validity and iOS support")
                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                    .foregroundStyle(Color.black.opacity(0.48))
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(Color.black.opacity(0.48))
                        }
                        .padding(.horizontal, 18)
                        .frame(minHeight: 68)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1.1) }
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 24)
                    .padding(.top, 24)

                    Text("ATH EXTERNAL / GAME SELECT")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(Color.white.opacity(0.68))
                        .padding(.top, 28)

                    Spacer(minLength: 38)
                }
                .frame(maxWidth: .infinity)
            }

            if licenseManager.maintenanceEnabled {
                ATHExternalMaintenanceOverlay(message: licenseManager.maintenanceMessage)
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showAbout) {
            ATHExternalAboutView()
                .environmentObject(licenseManager)
                .preferredColorScheme(.light)
        }
    }

    @ViewBuilder
    private func liveAssetRow(_ asset: ATHExternalReleaseAsset) -> some View {
        let item = patchStore.items.first { $0.packageURL.lastPathComponent.caseInsensitiveCompare(asset.fileName) == .orderedSame }
        let applied = item.map { DevicePatchService.latestReceipt(projectID: $0.id) != nil } ?? false
        let isSelected = selectedAssetID == asset.id
        VStack(alignment: .leading, spacing: 9) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    selectedAssetID = isSelected ? nil : asset.id
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: patchOperationAssetID == asset.id ? "arrow.triangle.2.circlepath" : applied ? "checkmark.circle.fill" : "arrow.down.circle")
                        .foregroundStyle(Color(red: 0.20, green: 0.56, blue: 0.34))
                    VStack(alignment: .leading, spacing: 3) {
                        Text(asset.buttonName).font(.system(size: 14, weight: .semibold, design: .rounded)).foregroundStyle(Color.black)
                        Text(".3106 · \(ByteCountFormatter.string(fromByteCount: Int64(asset.sizeBytes), countStyle: .file))").font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(Color.black.opacity(0.45))
                    }
                    Spacer()
                    Text(applied ? "APPLIED" : item != nil ? "READY" : "SELECTED")
                        .font(.system(size: 9, weight: .bold, design: .monospaced)).foregroundStyle(Color.black.opacity(0.55))
                    Image(systemName: isSelected ? "chevron.down" : "chevron.right").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.black.opacity(0.45))
                }
            }
            .buttonStyle(.plain)

            if isSelected {
                HStack(spacing: 8) {
                    Button(applied ? "Applied" : "Apply Patch") { operate(asset: asset, item: item, restore: false) }
                        .buttonStyle(.borderedProminent).tint(Color(red: 0.20, green: 0.56, blue: 0.34))
                        .disabled(applied || patchOperationAssetID != nil)
                    Button("Restore") { operate(asset: asset, item: item, restore: true) }
                        .buttonStyle(.bordered).tint(.black)
                        .disabled(!applied || patchOperationAssetID != nil)
                    if patchOperationAssetID == asset.id { ProgressView().tint(.black) }
                }
                if patchMessage.isEmpty == false { Text(patchMessage).font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(Color.black.opacity(0.58)) }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 15, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.48), lineWidth: 1) }
    }

    private func operate(asset: ATHExternalReleaseAsset, item: PatchLibraryItem?, restore: Bool) {
        if !restore && (!licenseManager.isActive || !licenseManager.injectionAllowed) {
            patchMessage = "Activation is required before Apply."
            return
        }
        guard patchOperationAssetID == nil else { return }
        patchOperationAssetID = asset.id
        patchMessage = restore ? "Restoring \(asset.buttonName)…" : item == nil ? "Preparing \(asset.buttonName)…" : "Applying \(asset.buttonName)…"
        Task { @MainActor in
            var resolvedItem = item
            if !restore && resolvedItem == nil {
                guard let url = await licenseManager.downloadExternalAsset(asset), let data = try? Data(contentsOf: url), patchStore.importPackage(data: data) else {
                    patchMessage = "Download/import failed."
                    patchOperationAssetID = nil
                    return
                }
                for _ in 0..<50 {
                    if let imported = patchStore.items.first(where: { $0.packageURL.lastPathComponent.caseInsensitiveCompare(asset.fileName) == .orderedSame }) {
                        resolvedItem = imported
                        break
                    }
                    try? await Task.sleep(nanoseconds: 200_000_000)
                }
            }
            let project = resolvedItem?.project
            let projectID = resolvedItem?.id
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    if restore {
                        guard let projectID, let receipt = DevicePatchService.latestReceipt(projectID: projectID) else { throw PatchPackageError.invalidProject }
                        try DevicePatchService.restore(receipt: receipt)
                    } else {
                        guard let project else { throw PatchPackageError.invalidProject }
                        _ = try DevicePatchService.apply(project: project)
                    }
                    DispatchQueue.main.async {
                        patchMessage = restore ? "Restore complete." : "Apply complete."
                        patchOperationAssetID = nil
                    }
                } catch {
                    DispatchQueue.main.async {
                        patchMessage = restore ? "Restore failed." : "Apply failed."
                        patchOperationAssetID = nil
                    }
                }
            }
        }
    }
}

private struct ATHExternalAboutView: View {
    @EnvironmentObject private var licenseManager: LicenseManager
    @Environment(\.dismiss) private var dismiss
    @State private var now = Date()

    private var remainingText: String {
        guard licenseManager.isActive else { return licenseManager.licenseStatus }
        guard let expiry = licenseManager.expirationDate else { return "Active — time not reported" }
        let seconds = max(0, Int(expiry.timeIntervalSince(now)))
        guard seconds > 0 else { return "Expired" }
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        return "\(days) days \(hours) hours remaining"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.94, green: 0.98, blue: 0.95).ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        Image("ATHExternalLogo")
                            .resizable().scaledToFill()
                            .frame(width: 86, height: 86)
                            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                            .overlay { RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62), lineWidth: 1.2) }

                        Text("ATH EXTERNAL")
                            .font(.system(size: 24, weight: .black, design: .monospaced))
                            .tracking(1.8)
                            .foregroundStyle(Color.black)
                        Text("Developer: ATHREGEDIT")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(red: 0.20, green: 0.56, blue: 0.34))

                        aboutCard(title: "ACTIVATION VALIDITY", icon: "checkmark.shield.fill") {
                            aboutRow("Status", licenseManager.isActive ? "ACTIVE / SERVER VERIFIED" : licenseManager.licenseStatus, color: licenseManager.isActive ? Color(red: 0.20, green: 0.56, blue: 0.34) : .orange)
                            aboutRow("Time left", remainingText, color: licenseManager.isActive ? Color(red: 0.20, green: 0.56, blue: 0.34) : .orange)
                        }

                        aboutCard(title: "SUPPORTED iOS VERSIONS", icon: "iphone") {
                            Text("iOS 17.0 – 18.7.1")
                            Text("iOS 26.0 – 26.7.2")
                            Text("iOS 27.0 – 27.3 beta 1")
                            Text("Support also depends on the signed build and required device permissions.")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundStyle(Color.black.opacity(0.52))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(24)
                }
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
            .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { value in
                now = value
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    @ViewBuilder
    private func aboutCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(title, systemImage: icon)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(Color(red: 0.20, green: 0.56, blue: 0.34))
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1) }
    }

    private func aboutRow(_ title: String, _ value: String, color: Color = .black) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(Color.black.opacity(0.48))
            Spacer()
            Text(value).font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(color).multilineTextAlignment(.trailing)
        }
    }
}

private struct ATHExternalMaintenanceOverlay: View {
    let message: String

    var body: some View {
        ZStack {
            Image("ATHLoginBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Image("ATHExternalLogo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 82, height: 82)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1)
                    }
                    .shadow(color: Color.black.opacity(0.10), radius: 18, y: 8)

                Text("ATH EXTERNAL")
                    .font(.system(size: 27, weight: .black, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(Color.white)
                    .padding(.top, 15)

                Text("MAINTENANCE MODE")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(2.0)
                    .foregroundStyle(Color(red: 0.28, green: 0.56, blue: 0.38))
                    .padding(.top, 9)

                VStack(spacing: 12) {
                    Image(systemName: "wrench.and.screwdriver.fill")
                        .font(.system(size: 30, weight: .semibold))
                        .foregroundStyle(Color.black)
                    Text(message)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color.black.opacity(0.70))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 26)
                .frame(maxWidth: 390, minHeight: 160)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color(red: 0.48, green: 0.82, blue: 0.62).opacity(0.72), lineWidth: 1.2)
                }
                .shadow(color: Color.black.opacity(0.08), radius: 18, y: 8)
                .padding(.top, 30)

                Text("LIVE STATUS / WAIT FOR ONLINE SIGNAL")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(Color.white.opacity(0.72))
                    .padding(.top, 24)
            }
            .padding(.horizontal, 24)
        }
        .allowsHitTesting(true)
    }
}

private struct FreeFireSection: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let imageName: String
    let mode: String
}
