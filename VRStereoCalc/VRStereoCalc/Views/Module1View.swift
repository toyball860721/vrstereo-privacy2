import SwiftUI

struct Module1View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var ia: Double = 65
    @State private var dist: Double = 150  // internal: always cm
    @State private var showSettings = false
    
    private var scale: Double { settings.ipd / ia }
    private var percH_cm: Double { settings.refHeight * scale }  // always cm
    private var percH_display: String {
        let isImp = settings.unitSystem == .imperial
        if percH_cm > 9999 {
            return isImp ? ">328ft" : ">99m"
        }
        if isImp {
            return toFeetString(percH_cm / 100.0)  // cm → m → ft string
        } else {
            return "\(Int(round(percH_cm)))"
        }
    }
    private var percH_unit: String {
        settings.unitSystem == .imperial ? "" : "cm"
    }
    private var mode: EffectMode { .from(scale: scale) }
    private var isImp: Bool { settings.unitSystem == .imperial }
    
    // Display distance with unit
    private var distDisplay: String {
        if isImp {
            return toFeetString(dist / 100.0)  // cm → m → ft string
        } else {
            return "\(Int(dist)) cm"
        }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Presets
                    HStack(spacing: 6) {
                        ForEach(iaPresets) { p in
                            PresetButton(
                                title: p.name(settings.language),
                                isSelected: ia == p.ia,
                                color: p.color
                            ) {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    ia = p.ia; dist = p.dist
                                }
                            }
                        }
                    }
                    
                    // IA slider — always mm
                    LabeledSlider(label: settings.language == .en ? "Interaxial Distance (IA)" : "基线距离 IA",
                                 unit: "mm", value: $ia, range: 2...500, step: 1, color: mode.color)
                    
                    // Distance slider — show cm or ft
                    VStack(spacing: 4) {
                        HStack {
                            Text(settings.language == .en ? "Shooting Distance" : "拍摄距离 Distance")
                                .font(.subheadline).foregroundStyle(.secondary)
                            Spacer()
                            Text(distDisplay)
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(mode.color).monospacedDigit()
                        }
                        Slider(value: $dist, in: 20...600, step: 5).tint(mode.color)
                    }
                    .padding(.bottom, 6)
                    
                    // Stats
                    HStack(spacing: 8) {
                        StatCard(label: settings.language == .en ? "Perceived Scale" : "感知倍率",
                                value: formatScale(scale), color: mode.color)
                        StatCard(label: settings.language == .en ? "Perceived Height" : "感知身高",
                                value: percH_display, unit: percH_unit, color: mode.color)
                    }
                    
                    // Mode badge
                    HStack {
                        Circle().fill(mode.color).frame(width: 10, height: 10)
                        Text(mode.name(lang: settings.language)).font(.subheadline.weight(.bold))
                        Text("—").foregroundStyle(.secondary)
                        Text(mode.desc(lang: settings.language)).font(.subheadline).foregroundStyle(.secondary).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(mode.color.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    
                    // Visualization
                    IADiagramView(ia: ia, dist: dist, scale: scale, mode: mode, distLabel: distDisplay)
                        .frame(height: 200)
                        .background(Color.secondary.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    
                    GuideBox(text: settings.language == .en ?
                        "Guide: Adjust IA to change viewer's perceived scale.\n\n• IA < 65mm = objects appear larger (macro)\n• IA = 65mm = natural 1:1 vision\n• IA > 65mm = objects appear smaller (miniature)\n\nTap presets for quick scene setups." :
                        "使用说明：调节基线距离(IA)改变观众的空间尺度感知。\n\n• IA < 65mm → 物体显大（微距效果）\n• IA = 65mm → 自然1:1视觉\n• IA > 65mm → 物体显小（微缩效果）\n\n点击预设快速切换场景。实线=真实轮廓，虚线=感知轮廓。")
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "IA Scale" : "基线感知尺度")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: { Image(systemName: "gearshape.fill") }
                }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}

// MARK: - IA Diagram
struct IADiagramView: View {
    let ia: Double
    let dist: Double  // always cm internally
    let scale: Double
    let mode: EffectMode
    let distLabel: String  // pre-formatted with correct unit
    
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let midY = h * 0.48
            let camX: CGFloat = 50
            let eyeSpread = CGFloat(min(max(ia / 4.0, 3.0), 45.0))
            let subjectX = CGFloat(140.0 + (dist - 20.0) / 580.0 * Double(w - 220))
            let cgScale = CGFloat(min(scale, 5.0))
            let realH: CGFloat = 80
            let realW: CGFloat = 22
            let percHPx: CGFloat = min(max(realH * min(cgScale, 5.0), 4.0), 160.0)
            let percW: CGFloat = min(realW * min(cgScale, 3.0), 66.0)
            
            ZStack(alignment: .topLeading) {
                // Sight lines
                ForEach(0..<4, id: \.self) { i in
                    let fromY = midY + (i < 2 ? -eyeSpread / 2.0 : eyeSpread / 2.0)
                    let toY = midY + (i % 2 == 0 ? -45.0 : 45.0)
                    Path { p in
                        p.move(to: CGPoint(x: camX, y: fromY))
                        p.addLine(to: CGPoint(x: subjectX, y: toY))
                    }
                    .stroke(Color.secondary.opacity(0.2), style: StrokeStyle(lineWidth: 0.5, dash: [4, 3]))
                }
                
                // Left eye
                Circle().stroke(Color.secondary, lineWidth: 1.5)
                    .frame(width: 16, height: 16).position(x: camX, y: midY - eyeSpread / 2.0)
                Circle().fill(Color.secondary)
                    .frame(width: 6, height: 6).position(x: camX, y: midY - eyeSpread / 2.0)
                // Right eye
                Circle().stroke(Color.secondary, lineWidth: 1.5)
                    .frame(width: 16, height: 16).position(x: camX, y: midY + eyeSpread / 2.0)
                Circle().fill(Color.secondary)
                    .frame(width: 6, height: 6).position(x: camX, y: midY + eyeSpread / 2.0)
                
                // Labels
                Text("L").font(.caption2).foregroundStyle(.secondary)
                    .position(x: camX, y: midY - eyeSpread / 2.0 - 16)
                Text("R").font(.caption2).foregroundStyle(.secondary)
                    .position(x: camX, y: midY + eyeSpread / 2.0 + 16)
                Text("IA \(Int(ia))mm").font(.caption).foregroundStyle(.secondary)
                    .position(x: camX + 4, y: midY + eyeSpread / 2.0 + 30)
                
                // Distance line with pre-formatted label
                Path { p in
                    p.move(to: CGPoint(x: camX, y: h - 18))
                    p.addLine(to: CGPoint(x: subjectX, y: h - 18))
                }
                .stroke(mode.color.opacity(0.5), style: StrokeStyle(lineWidth: 1, dash: [5, 3]))
                Text(distLabel).font(.caption.weight(.semibold)).foregroundColor(mode.color)
                    .position(x: (camX + subjectX) / 2.0, y: h - 6)
                
                // Real silhouette
                RoundedRectangle(cornerRadius: 5)
                    .stroke(Color.secondary.opacity(0.5), lineWidth: 1)
                    .frame(width: realW, height: realH).position(x: subjectX, y: midY)
                Circle().stroke(Color.secondary.opacity(0.5), lineWidth: 1)
                    .frame(width: 14, height: 14).position(x: subjectX, y: midY - realH / 2.0 - 10)
                
                // Perceived silhouette
                RoundedRectangle(cornerRadius: 6)
                    .stroke(mode.color, style: StrokeStyle(lineWidth: 2.5, dash: [6, 4]))
                    .frame(width: percW, height: percHPx).position(x: subjectX, y: midY)
                Circle()
                    .stroke(mode.color, style: StrokeStyle(lineWidth: 2.5, dash: [6, 4]))
                    .frame(width: percW * 0.5, height: percW * 0.5)
                    .position(x: subjectX, y: midY - percHPx / 2.0 - percW * 0.15)
                
                // Scale readout
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatScale(scale)).font(.title.weight(.heavy)).foregroundColor(mode.color)
                    Text(mode.nameEn).font(.caption.weight(.semibold)).foregroundColor(mode.color)
                }
                .position(x: w - 55, y: midY)
            }
        }
    }
}
