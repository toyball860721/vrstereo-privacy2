import SwiftUI

struct ContentView: View {
    @EnvironmentObject var settings: AppSettings
    @State private var selectedTab = 0
    @State private var showSettings = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            Module1View()
                .tabItem {
                    Image(systemName: "eye.circle.fill")
                    Text(settings.language == .en ? "IA Scale" : "基线感知")
                }
                .tag(0)
            
            Module2View()
                .tabItem {
                    Image(systemName: "camera.metering.center.weighted")
                    Text(settings.language == .en ? "FOV" : "焦段FOV")
                }
                .tag(1)
            
            Module3View()
                .tabItem {
                    Image(systemName: "arrow.left.and.right.circle.fill")
                    Text(settings.language == .en ? "Comfort" : "舒适深度")
                }
                .tag(2)
            
            Module4View()
                .tabItem {
                    Image(systemName: "camera.on.rectangle.fill")
                    Text(settings.language == .en ? "Cameras" : "相机库")
                }
                .tag(3)
            
            Module5View()
                .tabItem {
                    Image(systemName: "square.grid.3x3.fill")
                    Text(settings.language == .en ? "PPD" : "分辨率")
                }
                .tag(4)
            
            Module6View()
                .tabItem {
                    Image(systemName: "wrench.and.screwdriver.fill")
                    Text(settings.language == .en ? "Tools" : "速查工具")
                }
                .tag(5)
        }
        .tint(.mMini)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @EnvironmentObject var settings: AppSettings
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(settings.language == .en ? "Language" : "语言", selection: $settings.language) {
                        ForEach(AppLanguage.allCases, id: \.self) { lang in
                            Text(lang.display).tag(lang)
                        }
                    }
                    
                    Picker(settings.language == .en ? "Units" : "单位制", selection: $settings.unitSystem) {
                        ForEach(UnitSystem.allCases, id: \.self) { u in
                            Text(u.display).tag(u)
                        }
                    }
                    
                    Toggle(settings.language == .en ? "Dark Mode" : "深色模式",
                           isOn: $settings.darkMode)
                } header: {
                    Text(settings.language == .en ? "General" : "通用设置")
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(settings.language == .en ? "IPD" : "瞳距 IPD")
                                .font(.subheadline)
                            Spacer()
                            Text(String(format: "%.1f mm", settings.ipd))
                                .font(.subheadline.weight(.semibold))
                                .monospacedDigit()
                                .foregroundColor(.mGod)
                        }
                        Slider(value: $settings.ipd, in: 50...80, step: 0.5)
                            .tint(.mGod)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(settings.language == .en ? "Reference Height" : "参照身高")
                                .font(.subheadline)
                            Spacer()
                            if settings.unitSystem == .imperial {
                                Text(toFeetString(settings.refHeight / 100.0))
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundColor(.mNatural)
                            } else {
                                Text("\(Int(settings.refHeight)) cm")
                                    .font(.subheadline.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundColor(.mNatural)
                            }
                        }
                        Slider(value: $settings.refHeight, in: 100...220, step: 1)
                            .tint(.mNatural)
                    }
                } header: {
                    Text(settings.language == .en ? "Parameters" : "参数设置")
                }
                
                Section {
                    VStack(spacing: 12) {
                        Image("CopyrightLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 80)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        Text("CineCalc VR v1.0")
                            .font(.headline)
                        Text("VR立体拍摄参数计算器")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text("Stereoscopic VR Production Calculator")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        Text("© 2026 能力冇限. All rights reserved.")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                } header: {
                    Text(settings.language == .en ? "About" : "关于")
                }
            }
            .navigationTitle(settings.language == .en ? "Settings" : "设置")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(settings.language == .en ? "Done" : "完成") {
                        dismiss()
                    }
                    .font(.body.weight(.semibold))
                }
            }
        }
    }
}
