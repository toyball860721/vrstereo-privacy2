import SwiftUI
import Combine

// MARK: - App Settings
class AppSettings: ObservableObject {
    @AppStorage("language") var language: AppLanguage = .zh
    @AppStorage("unitSystem") var unitSystem: UnitSystem = .metric
    @AppStorage("darkMode") var darkMode: Bool = true
    @AppStorage("ipd") var ipd: Double = 65
    @AppStorage("refHeight") var refHeight: Double = 160
}

enum AppLanguage: String, CaseIterable {
    case zh, en, ja
    var display: String {
        switch self {
        case .zh: return "中文"
        case .en: return "English"
        case .ja: return "日本語"
        }
    }
}

enum UnitSystem: String, CaseIterable {
    case metric, imperial
    var display: String {
        switch self {
        case .metric: return "公制 Metric"
        case .imperial: return "英制 Imperial"
        }
    }
}

// MARK: - Effect Mode
struct EffectMode {
    let key: String
    let color: Color
    
    var nameZh: String {
        switch key {
        case "giant": return "巨大压迫"
        case "face": return "面部临场"
        case "natural": return "自然视觉"
        case "mini": return "微缩沙盘"
        case "god": return "上帝视角"
        default: return ""
        }
    }
    var nameEn: String {
        switch key {
        case "giant": return "Giant Presence"
        case "face": return "Intimate Face"
        case "natural": return "Natural Vision"
        case "mini": return "Miniature World"
        case "god": return "God View"
        default: return ""
        }
    }
    var nameJa: String {
        switch key {
        case "giant": return "巨大圧迫"
        case "face": return "顔面臨場"
        case "natural": return "自然視覚"
        case "mini": return "ミニチュア"
        case "god": return "神視点"
        default: return ""
        }
    }
    func name(lang: AppLanguage) -> String {
        switch lang {
        case .zh: return nameZh
        case .en: return nameEn
        case .ja: return nameJa
        }
    }
    var descZh: String {
        switch key {
        case "giant": return "道具特写、肢体侵入、恐惧压迫感"
        case "face": return "情感独白、演员近景特写"
        case "natural": return "对话、中景跟镜、室内走动"
        case "mini": return "场景俯视全景、微缩剧场"
        case "god": return "开场序幕、宿命俯瞰"
        default: return ""
        }
    }
    var descEn: String {
        switch key {
        case "giant": return "Props close-up, limb intrusion, fear"
        case "face": return "Emotional monologue, close-up"
        case "natural": return "Dialogue, mid-shot, indoor"
        case "mini": return "Overview, establishing, miniature"
        case "god": return "Opening, fate, extreme miniature"
        default: return ""
        }
    }
    func desc(lang: AppLanguage) -> String {
        lang == .en ? descEn : descZh
    }
    
    static func from(scale s: Double) -> EffectMode {
        if s >= 7 { return EffectMode(key: "giant", color: .mGiant) }
        if s >= 2.5 { return EffectMode(key: "face", color: .mFace) }
        if s >= 0.7 { return EffectMode(key: "natural", color: .mNatural) }
        if s >= 0.2 { return EffectMode(key: "mini", color: .mMini) }
        return EffectMode(key: "god", color: .mGod)
    }
}

// MARK: - Colors
extension Color {
    static let mGiant = Color(red: 192/255, green: 80/255, blue: 64/255)
    static let mFace = Color(red: 192/255, green: 112/255, blue: 48/255)
    static let mNatural = Color(red: 74/255, green: 144/255, blue: 104/255)
    static let mMini = Color(red: 74/255, green: 128/255, blue: 192/255)
    static let mGod = Color(red: 112/255, green: 96/255, blue: 176/255)
}

// MARK: - IA Presets
struct IAPreset: Identifiable {
    let id = UUID()
    let nameZh: String
    let nameEn: String
    let ia: Double
    let dist: Double
    let color: Color
    
    func name(_ lang: AppLanguage) -> String {
        lang == .en ? nameEn : nameZh
    }
}

let iaPresets: [IAPreset] = [
    IAPreset(nameZh: "巨大压迫", nameEn: "Giant", ia: 6, dist: 45, color: .mGiant),
    IAPreset(nameZh: "面部临场", nameEn: "Intimate", ia: 12, dist: 65, color: .mFace),
    IAPreset(nameZh: "自然视觉", nameEn: "Natural", ia: 65, dist: 150, color: .mNatural),
    IAPreset(nameZh: "微缩沙盘", nameEn: "Miniature", ia: 220, dist: 400, color: .mMini),
    IAPreset(nameZh: "上帝视角", nameEn: "God View", ia: 500, dist: 550, color: .mGod),
]

let flPresets: [Int] = [14, 24, 35, 50, 85, 135]

// MARK: - Camera Data
struct VRCamera: Identifiable, Codable {
    var id = UUID()
    var name: String
    var ia: Double
    var sw: Double
    var sh: Double
    var fov: Double
    var type: String
    var note: String
    var sensor: String
    var isCustom: Bool = false
}

let presetCameras: [VRCamera] = [
    VRCamera(name: "Canon R5C + RF 5.2mm", ia: 60, sw: 36, sh: 24, fov: 190, type: "VR180", note: "Dual Fisheye", sensor: "FF"),
    VRCamera(name: "Blackmagic URSA Cine Immersive", ia: 64, sw: 36, sh: 24, fov: 180, type: "Immersive", note: "Apple Immersive Video 8K", sensor: "Custom"),
    VRCamera(name: "Insta360 Titan", ia: 120, sw: 17.3, sh: 13, fov: 360, type: "3D-360", note: "10×MFT 11K", sensor: "MFT"),
    VRCamera(name: "Z CAM V1 Pro", ia: 65, sw: 17.3, sh: 13, fov: 360, type: "3D-360", note: "8 Lenses 8K", sensor: "MFT"),
    VRCamera(name: "Kandao Obsidian Pro", ia: 80, sw: 17.3, sh: 13, fov: 360, type: "3D-360", note: "8K Stereo 360", sensor: "MFT"),
    VRCamera(name: "Insta360 EVO", ia: 48, sw: 6.2, sh: 4.6, fov: 180, type: "VR180", note: "Consumer 5.7K", sensor: "1/2.3 inch"),
    VRCamera(name: "Vuze XR", ia: 42, sw: 6.2, sh: 4.6, fov: 180, type: "VR180", note: "5.7K Dual Mode", sensor: "1/2.3 inch"),
    VRCamera(name: "RED V-Raptor Dual Rig", ia: 65, sw: 40.96, sh: 21.6, fov: 180, type: "Custom", note: "Cinema 8K", sensor: "VV"),
    VRCamera(name: "Sony Venice 2 Dual Rig", ia: 65, sw: 36, sh: 24, fov: 180, type: "Custom", note: "Cinema FF", sensor: "FF"),
]

// MARK: - Headset Data
struct VRHeadset: Identifiable {
    let id = UUID()
    let name: String
    let ppd: Double
    let hFov: Double
}

let headsets: [VRHeadset] = [
    VRHeadset(name: "Meta Quest 3", ppd: 25, hFov: 110),
    VRHeadset(name: "Apple Vision Pro", ppd: 34, hFov: 100),
    VRHeadset(name: "Meta Quest Pro", ppd: 22, hFov: 106),
    VRHeadset(name: "PSVR 2", ppd: 19, hFov: 110),
    VRHeadset(name: "HTC Vive Pro 2", ppd: 19, hFov: 120),
]

// MARK: - Helpers
func formatScale(_ s: Double) -> String {
    if s >= 10 { return "\(Int(round(s)))×" }
    if s >= 1 { return String(format: "%.1f×", s) }
    return String(format: "%.2f×", s)
}

func toFeetString(_ m: Double) -> String {
    let totalInches = m * 39.3701
    let ft = Int(totalInches / 12)
    let inches = Int(totalInches.truncatingRemainder(dividingBy: 12))
    return "\(ft)'\(inches)\""
}
