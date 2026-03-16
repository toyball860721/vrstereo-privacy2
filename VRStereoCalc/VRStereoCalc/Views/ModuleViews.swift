import SwiftUI
import Foundation

// MARK: ===== MODULE 2: FOV & Focal Plane =====
struct Module2View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var fl: Double = 35
    @State private var d: Double = 3
    @State private var refType = "male"
    @State private var customH: Double = 1.0
    @State private var customW: Double = 0.5
    @State private var showSettings = false
    
    private let SW: Double = 36, SH: Double = 24
    private var hRad: Double { 2 * atan(SW / 2 / fl) }
    private var vRad: Double { 2 * atan(SH / 2 / fl) }
    private var hDeg: Double { hRad * 180 / .pi }
    private var vDeg: Double { vRad * 180 / .pi }
    private var fpW: Double { SW * d / fl }
    private var fpH: Double { SH * d / fl }
    private var refH: Double {
        switch refType {
        case "male": return 1.75
        case "female": return 1.6
        case "child": return 1.2
        default: return customH
        }
    }
    private var isImp: Bool { settings.unitSystem == .imperial }
    private var dU: String { isImp ? "ft" : "m" }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // FL Presets
                    HStack(spacing: 6) {
                        ForEach(flPresets, id: \.self) { f in
                            PresetButton(title: "\(f)mm", isSelected: Int(fl) == f, color: .mMini) {
                                withAnimation { fl = Double(f) }
                            }
                        }
                    }
                    
                    LabeledSlider(label: settings.language == .en ? "Focal Length (FL)" : "焦距 Focal Length",
                                 unit: "mm", value: $fl, range: 8...200, step: 1, color: .mMini)
                    LabeledSlider(label: settings.language == .en ? "Distance (D)" : "拍摄距离 Distance",
                                 unit: dU, value: $d, range: 0.5...20, step: 0.5, color: .mMini, decimals: 1)
                    
                    // Stats row
                    let dFPW = isImp ? fpW * 3.2808 : fpW
                    let dFPH = isImp ? fpH * 3.2808 : fpH
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 6) {
                        StatCard(label: "HFOV", value: String(format: "%.1f", hDeg), unit: "°", color: .mMini, small: true)
                        StatCard(label: "VFOV", value: String(format: "%.1f", vDeg), unit: "°", color: .mMini, small: true)
                        StatCard(label: settings.language == .en ? "FP W" : "焦面宽",
                                value: String(format: "%.2f", dFPW), unit: dU, small: true)
                        StatCard(label: settings.language == .en ? "FP H" : "焦面高",
                                value: String(format: "%.2f", dFPH), unit: dU, small: true)
                    }
                    
                    // === Compact FOV cone ===
                    HStack(spacing: 0) {
                        // Cone diagram (left 65%)
                        GeometryReader { geo in
                            let w = geo.size.width
                            let h = geo.size.height
                            let camX: CGFloat = 16
                            let camY: CGFloat = h * 0.5
                            let maxPlane: CGFloat = w - 8
                            let planeX: CGFloat = min(max(50 + CGFloat(d - 0.5) / 19.5 * (w - 70), 50), maxPlane)
                            let halfAng = CGFloat(hRad) / 2.0
                            let rayLen = planeX - camX
                            let topY = max(camY - tan(halfAng) * rayLen, 4)
                            let botY = min(camY + tan(halfAng) * rayLen, h - 4)
                            
                            ZStack(alignment: .topLeading) {
                                Path { p in
                                    p.move(to: CGPoint(x: camX, y: camY))
                                    p.addLine(to: CGPoint(x: planeX, y: topY))
                                    p.addLine(to: CGPoint(x: planeX, y: botY))
                                    p.closeSubpath()
                                }.fill(Color.mMini.opacity(0.08))
                                
                                Path { p in
                                    p.move(to: CGPoint(x: planeX, y: max(topY, 4)))
                                    p.addLine(to: CGPoint(x: planeX, y: min(botY, h - 4)))
                                }.stroke(Color.mMini, lineWidth: 2)
                                
                                Circle().fill(Color.primary).frame(width: 7, height: 7).position(x: camX, y: camY)
                                
                                Text(String(format: "%.1f%@", isImp ? d * 3.2808 : d, dU))
                                    .font(.caption2.weight(.bold)).foregroundColor(.mMini)
                                    .position(x: min(planeX, maxPlane - 16), y: min(botY + 10, h - 6))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        
                        // FOV readout (right 35%)
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(String(format: "%.1f°", hDeg))
                                .font(.title3.weight(.bold)).foregroundColor(.mMini)
                            Text("HFOV").font(.caption2).foregroundStyle(.tertiary)
                            Text(String(format: "%.1f°", vDeg))
                                .font(.subheadline.weight(.semibold)).foregroundColor(.mMini)
                            Text("VFOV").font(.caption2).foregroundStyle(.tertiary)
                        }
                        .frame(width: 80)
                        .padding(.trailing, 4)
                    }
                    .frame(height: 100)
                    .padding(8)
                    .background(Color.secondary.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // === Reference figure selector ===
                    SectionLabel(text: settings.language == .en ? "Reference Figure" : "参照人物")
                    HStack(spacing: 6) {
                        ForEach(["male", "female", "child", "custom"], id: \.self) { t in
                            let lab: String = {
                                switch t {
                                case "male": return "1.75m"
                                case "female": return "1.6m"
                                case "child": return "1.2m"
                                default: return settings.language == .en ? "Custom" : "自定义"
                                }
                            }()
                            let icon: String = {
                                switch t {
                                case "male": return "figure.stand"
                                case "female": return "figure.stand.dress"
                                case "child": return "figure.and.child.holdinghands"
                                default: return "square.dashed"
                                }
                            }()
                            Button {
                                refType = t
                            } label: {
                                VStack(spacing: 2) {
                                    Image(systemName: icon).font(.caption)
                                    Text(lab).font(.caption2.weight(.semibold))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(refType == t ? Color.mNatural : Color.secondary.opacity(0.1))
                                .foregroundColor(refType == t ? .white : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    if refType == "custom" {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading) {
                                Text("H (m)").font(.caption).foregroundStyle(.secondary)
                                TextField("1.0", value: $customH, format: .number)
                                    .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                            }
                            VStack(alignment: .leading) {
                                Text("W (m)").font(.caption).foregroundStyle(.secondary)
                                TextField("0.5", value: $customW, format: .number)
                                    .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                            }
                        }
                    }
                    
                    // === Viewfinder: person ratio bar (simple, no overflow) ===
                    let fillPct = min(refH / max(fpH, 0.01), 3.0)
                    let fillPctInt = Int(min(fillPct * 100, 999))
                    
                    VStack(spacing: 8) {
                        Text(settings.language == .en ? "Subject in frame" : "人物在画面中的占比")
                            .font(.caption).foregroundStyle(.tertiary)
                        
                        // Ratio bar
                        GeometryReader { geo in
                            let barW = geo.size.width
                            let fillW = barW * CGFloat(min(fillPct, 1.0))
                            
                            ZStack(alignment: .leading) {
                                // Full bar background
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.secondary.opacity(0.08))
                                
                                // Fill
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(fillPct > 1.0 ? Color.mFace.opacity(0.3) : Color.mNatural.opacity(0.25))
                                    .frame(width: max(fillW, 4))
                                
                                // Person icon at fill edge
                                Image(systemName: "figure.stand")
                                    .font(.system(size: 18))
                                    .foregroundColor(fillPct > 1.0 ? .mFace : .mNatural)
                                    .position(x: min(fillW, barW - 12), y: 16)
                            }
                        }
                        .frame(height: 32)
                        
                        // Labels
                        HStack {
                            Text(String(format: "%.2fm", refH))
                                .font(.caption.weight(.semibold)).foregroundColor(.mNatural)
                            Text(settings.language == .en ? "fills" : "占")
                                .font(.caption).foregroundStyle(.secondary)
                            Text("\(fillPctInt)%")
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(fillPct > 1.0 ? .mFace : .mMini)
                            Text(settings.language == .en ? "of frame height" : "画面高度")
                                .font(.caption).foregroundStyle(.secondary)
                            Spacer()
                            Text(String(format: "%.2f×%.2f%@", isImp ? fpW*3.2808 : fpW, isImp ? fpH*3.2808 : fpH, dU))
                                .font(.caption2).foregroundStyle(.tertiary)
                        }
                        
                        if fillPct > 1.0 {
                            Text(settings.language == .en ? "Subject exceeds frame — consider wider lens or more distance" :
                                    "人物超出画面 — 考虑使用更广焦距或增加距离")
                                .font(.caption).foregroundColor(.mFace)
                        }
                    }
                    .padding(12)
                    .background(Color.secondary.opacity(0.04))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    GuideBox(text: settings.language == .en ?
                        "The bar shows how much of the frame height your subject fills. 100% = subject exactly fills the frame. Over 100% = subject is cropped." :
                        "进度条显示人物占焦平面高度的百分比。100%=恰好填满画面。超过100%=人物被裁切，需调整焦距或距离。")
                }
                .padding(.horizontal).padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "FOV & Focal Plane" : "焦段FOV")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gearshape.fill") } } }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}

// MARK: ===== MODULE 3: Stereo Comfort =====
struct Module3View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var ia: Double = 65
    @State private var nearD: Double = 1.5
    @State private var farD: Double = 20
    @State private var convD: Double = 3
    @State private var showConcept = false
    @State private var showSettings = false
    @State private var lockIA = false
    @State private var lockNear = false
    @State private var lockFar = false
    @State private var lockConv = false
    
    private var rule30Min: Double { ia * 30.0 / 1000.0 }
    private var nearPar: Double { abs(ia * (1.0/nearD - 1.0/convD)) }
    private var farPar: Double { abs(ia * (1.0/convD - 1.0/farD)) }
    private var nearPct: Double { nearPar }
    private var farPct: Double { farPar }
    private var nearOk: Bool { nearD >= rule30Min }
    private var ok: Bool { nearPct <= 3 && farPct <= 3 }
    private var isImp: Bool { settings.unitSystem == .imperial }
    private var dU: String { isImp ? "ft" : "m" }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    lockSlider(label: settings.language == .en ? "Interaxial (IA)" : "基线距离 IA",
                              unit: "mm", value: $ia, range: 2...200, step: 1,
                              color: .mFace, locked: $lockIA, recMin: nil, recMax: nil)
                    
                    lockSlider(label: settings.language == .en ? "Nearest Subject" : "最近被摄体",
                              unit: dU, value: $nearD, range: 0.1...10, step: 0.1,
                              color: nearOk ? .mNatural : .mGiant, locked: $lockNear,
                              recMin: lockIA ? recNearMin : nil, recMax: nil, dec: 1)
                    
                    lockSlider(label: settings.language == .en ? "Farthest Subject" : "最远被摄体",
                              unit: dU, value: $farD, range: 1...100, step: 1,
                              color: .mMini, locked: $lockFar, recMin: nil, recMax: nil)
                    
                    lockSlider(label: settings.language == .en ? "Convergence (ZPS)" : "汇聚点 ZPS",
                              unit: dU, value: $convD, range: 0.3...50, step: 0.1,
                              color: .mGod, locked: $lockConv,
                              recMin: lockNear ? nearD : nil, recMax: lockFar ? farD : nil, dec: 1)
                    
                    HStack(spacing: 6) {
                        StatCard(label: "1/30 Min", value: String(format: "%.2f", isImp ? rule30Min*3.2808 : rule30Min),
                                unit: dU, color: nearOk ? .mNatural : .mGiant, small: true)
                        StatCard(label: settings.language == .en ? "Neg.%" : "负视差",
                                value: String(format: "%.1f", nearPct), unit: "%",
                                color: nearPct <= 3 ? .mNatural : .mGiant, small: true)
                        StatCard(label: settings.language == .en ? "Pos.%" : "正视差",
                                value: String(format: "%.1f", farPct), unit: "%",
                                color: farPct <= 3 ? .mNatural : .mGiant, small: true)
                    }
                    
                    StatusBanner(ok: ok,
                                okText: settings.language == .en ? "Stereo depth within comfort zone" : "✓ 立体深度在舒适区间内",
                                warnText: settings.language == .en ? "Parallax exceeds 3%" : "⚠ 视差超出3%")
                    
                    if !nearOk {
                        StatusBanner(ok: false, okText: "",
                                    warnText: "1/30: IA \(Int(ia))mm → min ≥ \(String(format: "%.2f", isImp ? rule30Min*3.2808 : rule30Min))\(dU)")
                    }
                    
                    if lockIA || lockNear || lockFar || lockConv {
                        HStack(spacing: 6) {
                            Image(systemName: "pin.fill").font(.caption2).foregroundColor(.mGod)
                            Text(settings.language == .en ? "Pinned values locked. Green = recommended range." :
                                    "已锁定值。绿色=建议范围。")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                        .padding(10).background(Color.mGod.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    
                    DisclosureGroup(settings.language == .en ? "What is parallax?" : "什么是视差？", isExpanded: $showConcept) {
                        VStack(alignment: .leading, spacing: 10) {
                            cRow(c: .mGiant, t: settings.language == .en ? "Negative (−)" : "负视差 (−)",
                                 d: settings.language == .en ? "Object before ZPS → floats in front" : "ZPS之前 → 浮出屏幕")
                            cRow(c: .mMini, t: settings.language == .en ? "Positive (+)" : "正视差 (+)",
                                 d: settings.language == .en ? "Object behind ZPS → sinks behind" : "ZPS之后 → 沉入屏幕")
                            cRow(c: .mGod, t: settings.language == .en ? "Zero (ZPS)" : "零视差 ZPS",
                                 d: settings.language == .en ? "On screen plane, most comfortable" : "在屏幕平面，最舒适")
                        }.padding(.top, 8)
                    }.font(.subheadline.weight(.medium)).tint(.mGod)
                    
                    GuideBox(text: settings.language == .en ?
                        "• 1/30 Rule: IA ≤ 1/30 nearest distance\n• 3% max parallax\n• Pin values to see recommended ranges" :
                        "• 1/30法则：IA ≤ 最近距离的1/30\n• 视差不超过3%\n• 锁定参数查看建议范围")
                }
                .padding(.horizontal).padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "Stereo Comfort" : "舒适深度预算")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gearshape.fill") } } }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
    
    private var recNearMin: Double { ia * 30.0 / 1000.0 }
    
    func lockSlider(label: String, unit: String, value: Binding<Double>,
                   range: ClosedRange<Double>, step: Double,
                   color: Color, locked: Binding<Bool>,
                   recMin: Double?, recMax: Double?, dec: Int = 0) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(label).font(.subheadline).foregroundStyle(.secondary)
                Spacer()
                Text(dec > 0 ? String(format: "%.\(dec)f %@", value.wrappedValue, unit) :
                        "\(Int(value.wrappedValue)) \(unit)")
                    .font(.subheadline.weight(.semibold)).foregroundColor(color).monospacedDigit()
                Button { locked.wrappedValue.toggle() } label: {
                    Image(systemName: locked.wrappedValue ? "pin.fill" : "pin.slash")
                        .font(.caption).foregroundColor(locked.wrappedValue ? .mGod : .secondary.opacity(0.4))
                }.buttonStyle(.plain).frame(width: 28, height: 28)
            }
            ZStack(alignment: .leading) {
                if let rMin = recMin {
                    let rMax2 = recMax ?? range.upperBound
                    let total = range.upperBound - range.lowerBound
                    let sf = max(0, (rMin - range.lowerBound) / total)
                    let ef = min(1, (rMax2 - range.lowerBound) / total)
                    GeometryReader { g in
                        Rectangle().fill(Color.mNatural.opacity(0.18))
                            .frame(width: g.size.width * CGFloat(ef - sf))
                            .offset(x: g.size.width * CGFloat(sf))
                            .frame(height: 6).clipShape(RoundedRectangle(cornerRadius: 3))
                    }.frame(height: 6).padding(.horizontal, 2).offset(y: 12)
                }
                Slider(value: value, in: range, step: step).tint(color)
                    .disabled(locked.wrappedValue).opacity(locked.wrappedValue ? 0.5 : 1)
            }
        }.padding(.bottom, 6)
    }
    
    func cRow(c: Color, t: String, d: String) -> some View {
        HStack(spacing: 8) {
            Circle().fill(c).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 1) {
                Text(t).font(.subheadline.weight(.semibold)).foregroundColor(c)
                Text(d).font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(10).frame(maxWidth: .infinity, alignment: .leading)
        .background(c.opacity(0.06)).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: ===== MODULE 4: Camera Database =====
struct Module4View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var selected: UUID? = nil
    @State private var filter = "All"
    @State private var showAdd = false
    @State private var customs: [VRCamera] = []
    @State private var showSettings = false
    @State private var fName = ""
    @State private var fIA = "65"
    @State private var fSW = "36"
    @State private var fSH = "24"
    @State private var fFOV = "180"
    @State private var fNote = ""
    
    private let types = ["All", "VR180", "3D-360", "Immersive", "Custom"]
    private var allCams: [VRCamera] { presetCameras + customs }
    private var filtered: [VRCamera] { filter == "All" ? allCams : allCams.filter { $0.type == filter } }
    private var isImp: Bool { settings.unitSystem == .imperial }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // FIXED: equal width buttons in one row
                    HStack(spacing: 5) {
                        ForEach(types, id: \.self) { t in
                            Button {
                                filter = t
                            } label: {
                                Text(t)
                                    .font(.caption.weight(.semibold))
                                    .lineLimit(1).minimumScaleFactor(0.7)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(filter == t ? Color.mMini : Color.secondary.opacity(0.1))
                                    .foregroundColor(filter == t ? .white : .primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    
                    Button { withAnimation { showAdd.toggle() } } label: {
                        Label(settings.language == .en ? "Add Custom Camera" : "添加自定义相机", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity).padding(14)
                            .background(Color.mMini.opacity(0.08)).foregroundColor(.mMini)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.mMini.opacity(0.2), style: StrokeStyle(lineWidth: 1.5, dash: [6,4])))
                    }
                    
                    if showAdd {
                        VStack(spacing: 10) {
                            TextField(settings.language == .en ? "Camera Name" : "相机名称", text: $fName).textFieldStyle(.roundedBorder)
                            HStack(spacing: 10) {
                                VStack(alignment: .leading) { Text("IA (mm)").font(.caption).foregroundStyle(.secondary); TextField("65", text: $fIA).textFieldStyle(.roundedBorder).keyboardType(.numberPad) }
                                VStack(alignment: .leading) { Text("FOV (°)").font(.caption).foregroundStyle(.secondary); TextField("180", text: $fFOV).textFieldStyle(.roundedBorder).keyboardType(.numberPad) }
                            }
                            HStack(spacing: 10) {
                                VStack(alignment: .leading) { Text("Sensor W mm").font(.caption).foregroundStyle(.secondary); TextField("36", text: $fSW).textFieldStyle(.roundedBorder).keyboardType(.decimalPad) }
                                VStack(alignment: .leading) { Text("Sensor H mm").font(.caption).foregroundStyle(.secondary); TextField("24", text: $fSH).textFieldStyle(.roundedBorder).keyboardType(.decimalPad) }
                            }
                            TextField(settings.language == .en ? "Note" : "备注", text: $fNote).textFieldStyle(.roundedBorder)
                            HStack(spacing: 10) {
                                Button { guard !fName.isEmpty else { return }
                                    customs.append(VRCamera(name: fName, ia: Double(fIA) ?? 65, sw: Double(fSW) ?? 36, sh: Double(fSH) ?? 24, fov: Double(fFOV) ?? 180, type: "Custom", note: fNote.isEmpty ? "User" : fNote, sensor: "Custom", isCustom: true))
                                    fName="";fIA="65";fSW="36";fSH="24";fFOV="180";fNote="";showAdd=false
                                } label: {
                                    Text(settings.language == .en ? "Save" : "保存").font(.body.weight(.semibold)).frame(maxWidth: .infinity).padding(12)
                                        .background(Color.mNatural).foregroundColor(.white).clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                                Button { showAdd = false } label: {
                                    Text(settings.language == .en ? "Cancel" : "取消").font(.body).frame(maxWidth: .infinity).padding(12)
                                        .background(Color.secondary.opacity(0.1)).foregroundColor(.primary).clipShape(RoundedRectangle(cornerRadius: 10))
                                }
                            }
                        }.padding(14).background(.quaternary.opacity(0.3)).clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    
                    ForEach(filtered) { cam in
                        CameraCard(camera: cam, isExpanded: selected == cam.id, lang: settings.language, isImp: isImp) {
                            withAnimation(.easeInOut(duration: 0.2)) { selected = selected == cam.id ? nil : cam.id }
                        } onDelete: { customs.removeAll { $0.id == cam.id }; selected = nil }
                    }
                    
                    GuideBox(text: settings.language == .en ? "Browse VR cameras or add custom rigs." : "浏览VR相机或添加自定义设备。")
                }
                .padding(.horizontal).padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "Camera Database" : "VR相机库")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gearshape.fill") } } }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}

struct CameraCard: View {
    let camera: VRCamera; let isExpanded: Bool; let lang: AppLanguage; let isImp: Bool
    let onTap: () -> Void; let onDelete: () -> Void
    private var scale: Double { 65 / camera.ia }
    private var mode: EffectMode { .from(scale: scale) }
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onTap) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 4) {
                            Text(camera.name).font(.body.weight(.semibold))
                            if camera.isCustom { Image(systemName: "star.fill").font(.caption2).foregroundColor(.mFace) }
                        }
                        Text("\(camera.note) · \(camera.type)").font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("IA \(Int(camera.ia))mm").font(.subheadline.weight(.bold))
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Color.mMini.opacity(0.12)).foregroundColor(.mMini).clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }.buttonStyle(.plain)
            if isExpanded {
                Divider().padding(.vertical, 10)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 6) {
                    StatCard(label: "Sensor", value: camera.sensor, small: true)
                    StatCard(label: "Size", value: "\(camera.sw)×\(camera.sh)", unit: "mm", small: true)
                    StatCard(label: "FOV", value: "\(Int(camera.fov))", unit: "°", small: true)
                    StatCard(label: "Scale", value: formatScale(scale), color: mode.color, small: true)
                }
                let minD = camera.ia * 30 / 1000
                Text("1/30 min: \(String(format: "%.2f", isImp ? minD*3.2808 : minD))\(isImp ? "ft" : "m") · \(mode.name(lang: lang))")
                    .font(.subheadline).foregroundStyle(.secondary).padding(.top, 6)
                if camera.isCustom {
                    Button(action: onDelete) {
                        Label(lang == .en ? "Delete" : "删除", systemImage: "trash").font(.subheadline).foregroundColor(.mGiant)
                    }.padding(.top, 8)
                }
            }
        }
        .padding(14).background(isExpanded ? Color.mMini.opacity(0.06) : Color.secondary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(isExpanded ? Color.mMini.opacity(0.3) : .clear, lineWidth: 1))
    }
}

// MARK: ===== MODULE 5: Resolution / PPD (Redesigned) =====
struct Module5View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var showSettings = false
    
    // Headset specs with resolution requirements
    struct HeadsetSpec: Identifiable {
        let id = UUID()
        let name: String
        let perEyeH: Int  // per-eye horizontal res
        let perEyeV: Int  // per-eye vertical res
        let hFov: Int
        let ppd: Int
        let rec180SBS: String    // recommended 180 SBS
        let rec360SBS: String    // recommended 360 SBS
        let note: String
    }
    
    private let specs: [HeadsetSpec] = [
        HeadsetSpec(name: "Apple Vision Pro", perEyeH: 3660, perEyeV: 3200, hFov: 100, ppd: 34,
                   rec180SBS: "8K×8K SBS", rec360SBS: "12K×12K SBS", note: "MV-HEVC required. Apple recommends 6144×6144 minimum for spatial video."),
        HeadsetSpec(name: "Meta Quest 3", perEyeH: 2064, perEyeV: 2208, hFov: 110, ppd: 25,
                   rec180SBS: "5.7K×5.7K SBS", rec360SBS: "8K×8K SBS", note: "Supports H.264/H.265. 5760×5760 SBS is sweet spot for 180°."),
        HeadsetSpec(name: "Meta Quest Pro", perEyeH: 1800, perEyeV: 1920, hFov: 106, ppd: 22,
                   rec180SBS: "5.7K×5.7K SBS", rec360SBS: "7.7K×7.7K SBS", note: "Same codec support as Quest 3."),
        HeadsetSpec(name: "PSVR 2", perEyeH: 2000, perEyeV: 2040, hFov: 110, ppd: 19,
                   rec180SBS: "4K×4K SBS", rec360SBS: "5.7K×5.7K SBS", note: "Limited VR video format support."),
        HeadsetSpec(name: "HTC Vive Pro 2", perEyeH: 2448, perEyeV: 2448, hFov: 120, ppd: 19,
                   rec180SBS: "5.7K×5.7K SBS", rec360SBS: "8K×8K SBS", note: "PC-tethered. Supports high bitrate."),
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Intro
                    Text(settings.language == .en ?
                        "Recommended resolution for each VR headset to achieve native PPD clarity." :
                        "各VR头显达到原生PPD清晰度所需的推荐分辨率。")
                        .font(.subheadline).foregroundStyle(.secondary)
                    
                    // Headset cards
                    ForEach(specs) { spec in
                        VStack(alignment: .leading, spacing: 10) {
                            // Header
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(spec.name).font(.body.weight(.bold))
                                    Text("\(spec.perEyeH)×\(spec.perEyeV) " + (settings.language == .en ? "per eye" : "单眼"))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("\(spec.ppd) PPD").font(.subheadline.weight(.bold)).foregroundColor(.mMini)
                                    Text("\(spec.hFov)° FOV").font(.caption).foregroundStyle(.secondary)
                                }
                            }
                            
                            Divider()
                            
                            // Resolution recommendations
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("VR180").font(.caption.weight(.bold)).foregroundColor(.mGod)
                                    Text(spec.rec180SBS).font(.subheadline.weight(.semibold))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("3D-360").font(.caption.weight(.bold)).foregroundColor(.mNatural)
                                    Text(spec.rec360SBS).font(.subheadline.weight(.semibold))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            
                            // Note
                            Text(spec.note).font(.caption).foregroundStyle(.tertiary).lineSpacing(2)
                        }
                        .padding(14)
                        .background(Color.secondary.opacity(0.04))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.secondary.opacity(0.08), lineWidth: 0.5))
                    }
                    
                    // Format reference
                    VStack(alignment: .leading, spacing: 10) {
                        Text(settings.language == .en ? "Stereo Format Reference" : "立体格式参考").font(.subheadline.weight(.bold))
                        
                        fmtRow(name: "SBS", full: "Side-by-Side",
                               desc: settings.language == .en ? "L/R horizontal. H-res halved per eye. Most common." : "左右并排。水平分辨率减半。最常用格式。")
                        fmtRow(name: "T/B", full: "Top/Bottom",
                               desc: settings.language == .en ? "L/R stacked. V-res halved per eye." : "上下排列。垂直分辨率减半。")
                        fmtRow(name: "MV-HEVC", full: "Multiview HEVC",
                               desc: settings.language == .en ? "Apple spatial video codec. Required for Vision Pro. Encodes both eyes efficiently." : "Apple空间视频编码。Vision Pro必须使用。双眼高效编码。")
                    }
                    .padding(14).background(.quaternary.opacity(0.3)).clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    GuideBox(text: settings.language == .en ?
                        "PPD = Pixels Per Degree. Higher PPD = sharper image. Vision Pro has the highest PPD requirement (34). To fully utilize it, shoot at 8K+ with MV-HEVC encoding." :
                        "PPD = 每度像素数。越高越清晰。Vision Pro的PPD要求最高(34)，需8K以上+MV-HEVC编码才能充分发挥。Quest 3建议5.7K以上。")
                }
                .padding(.horizontal).padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "Resolution / PPD" : "分辨率PPD")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gearshape.fill") } } }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
    
    func fmtRow(name: String, full: String, desc: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(name).font(.subheadline.weight(.bold)).foregroundColor(.mGod)
                Text(full).font(.caption).foregroundStyle(.secondary)
            }
            Text(desc).font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct FormatNote: View {
    let name: String; let active: Bool; let desc: String
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(name).font(.subheadline.weight(.bold)).foregroundColor(active ? .mGod : .secondary).frame(width: 44, alignment: .leading)
            Text(desc).font(.subheadline).foregroundStyle(.secondary)
        }
    }
}

// MARK: ===== MODULE 6: Quick Tools =====
struct Module6View: View {
    @EnvironmentObject var settings: AppSettings
    @State private var tool = "height"
    @State private var val: Double = 1.7
    @State private var unitSys = "metric"
    @State private var ap: Double = 2.8
    @State private var dfl: Double = 35
    @State private var dDist: Double = 3
    @State private var showSettings = false
    
    private var isImp: Bool { settings.unitSystem == .imperial }
    private var dU: String { isImp ? "ft" : "m" }
    private var hyperfocal: Double { (dfl * dfl) / (ap * 0.03) }
    private var dofNear: Double { (dDist * 1000 * hyperfocal) / (hyperfocal + (dDist * 1000 - dfl)) }
    private var dofFar: Double { (dDist * 1000 * hyperfocal) / (hyperfocal - (dDist * 1000 - dfl)) }
    
    private let heights: [(String, String, Double)] = [
        ("Child", "儿童", 1.2), ("Seated", "坐姿", 1.2),
        ("Female avg", "女性平均", 1.6), ("Camera std", "标准机位", 1.7),
        ("Male avg", "男性平均", 1.75), ("High angle", "高角度", 2.2)
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    HStack(spacing: 6) {
                        ForEach([("height","ruler","拍摄高度","Height"),("convert","arrow.left.arrow.right","换算","Convert"),("dof","camera.aperture","景深","DOF")], id: \.0) { t in
                            Button { tool = t.0 } label: {
                                Label(settings.language == .en ? t.3 : t.2, systemImage: t.1)
                                    .font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(.vertical, 12)
                                    .background(tool == t.0 ? Color.mNatural : Color.secondary.opacity(0.1))
                                    .foregroundColor(tool == t.0 ? .white : .primary).clipShape(RoundedRectangle(cornerRadius: 10))
                            }.buttonStyle(.plain)
                        }
                    }
                    
                    if tool == "height" {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(heights, id: \.2) { h in
                                VStack(spacing: 4) {
                                    Text(isImp ? toFeetString(h.2) : String(format: "%.2fm", h.2)).font(.title3.weight(.heavy))
                                    Text(settings.language == .en ? h.0 : h.1).font(.subheadline).foregroundStyle(.secondary)
                                    Text(isImp ? String(format: "%.2fm", h.2) : toFeetString(h.2)).font(.caption).foregroundStyle(.tertiary)
                                }.frame(maxWidth: .infinity).padding(.vertical, 14)
                                    .background(Color.secondary.opacity(0.05)).clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    
                    if tool == "convert" {
                        LabeledSlider(label: "Value", unit: unitSys == "metric" ? "m" : "ft", value: $val, range: 0.1...100, step: 0.1, color: .mNatural, decimals: 1)
                        HStack(spacing: 8) {
                            PresetButton(title: "Metric", isSelected: unitSys == "metric", color: .mNatural) { unitSys = "metric" }
                            PresetButton(title: "Imperial", isSelected: unitSys == "imperial", color: .mNatural) { unitSys = "imperial" }
                        }
                        HStack(spacing: 6) {
                            if unitSys == "metric" {
                                StatCard(label: "m", value: String(format: "%.1f", val), unit: "m", small: true)
                                StatCard(label: "ft", value: toFeetString(val), small: true)
                                StatCard(label: "cm", value: "\(Int(round(val*100)))", unit: "cm", small: true)
                            } else {
                                StatCard(label: "ft", value: String(format: "%.1f", val), unit: "ft", small: true)
                                StatCard(label: "m", value: String(format: "%.2f", val*0.3048), unit: "m", small: true)
                                StatCard(label: "cm", value: "\(Int(round(val*30.48)))", unit: "cm", small: true)
                            }
                        }
                    }
                    
                    if tool == "dof" {
                        LabeledSlider(label: settings.language == .en ? "Aperture" : "光圈", unit: "f/\(String(format:"%.1f",ap))", value: $ap, range: 1...22, step: 0.1, color: .mFace, decimals: 1)
                        LabeledSlider(label: settings.language == .en ? "Focal Length" : "焦距", unit: "mm", value: $dfl, range: 8...200, step: 1, color: .mMini)
                        LabeledSlider(label: settings.language == .en ? "Focus Distance" : "对焦距离", unit: dU, value: $dDist, range: 0.3...20, step: 0.1, color: .mNatural, decimals: 1)
                        let nM = dofNear/1000; let fM = dofFar > 0 ? dofFar/1000 : Double.infinity; let tM = dofFar > 0 ? (dofFar-dofNear)/1000 : Double.infinity
                        let c: Double = isImp ? 3.2808 : 1
                        HStack(spacing: 6) {
                            StatCard(label: settings.language == .en ? "Near" : "近", value: String(format:"%.2f",nM*c), unit: dU, color: .mFace, small: true)
                            StatCard(label: settings.language == .en ? "Far" : "远", value: fM.isFinite ? String(format:"%.2f",fM*c) : "∞", unit: dU, color: .mMini, small: true)
                            StatCard(label: settings.language == .en ? "Total" : "总", value: tM.isFinite ? String(format:"%.2f",tM*c) : "∞", unit: dU, color: .mNatural, small: true)
                        }
                    }
                    
                    GuideBox(text: settings.language == .en ?
                        "• Height: Camera height affects VR spatial feel\n• Convert: Quick metric/imperial\n• DOF: Depth of field — VR needs large DOF" :
                        "• 高度：摄影机高度影响VR空间感\n• 换算：公制英制转换\n• 景深：VR通常需要大景深保持清晰")
                }
                .padding(.horizontal).padding(.bottom, 20)
            }
            .navigationTitle(settings.language == .en ? "Quick Tools" : "速查工具箱")
            .navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showSettings = true } label: { Image(systemName: "gearshape.fill") } } }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
    }
}
