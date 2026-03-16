import SwiftUI

// MARK: - Labeled Slider
struct LabeledSlider: View {
    let label: String
    let unit: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    var color: Color = .mNatural
    var decimals: Int = 0
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(decimals > 0 ? String(format: "%.\(decimals)f %@", value, unit) : "\(Int(value)) \(unit)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(color)
                    .monospacedDigit()
            }
            Slider(value: $value, in: range, step: step)
                .tint(color)
        }
        .padding(.bottom, 6)
    }
}

// MARK: - Stat Card
struct StatCard: View {
    let label: String
    let value: String
    var unit: String = ""
    var color: Color? = nil
    var small: Bool = false
    
    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(small ? .body.weight(.bold) : .title3.weight(.bold))
                    .foregroundColor(color ?? .primary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if !unit.isEmpty {
                    Text(unit)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, small ? 8 : 12)
        .padding(.horizontal, 8)
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Preset Button
struct PresetButton: View {
    let title: String
    let isSelected: Bool
    var color: Color = .mNatural
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(isSelected ? color : Color.secondary.opacity(0.12))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Guide Box
struct GuideBox: View {
    let text: String
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "info.circle")
                        .font(.subheadline)
                    Text(isExpanded ? "收起说明 Hide Guide" : "使用说明 Usage Guide")
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            
            if isExpanded {
                Text(text)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(5)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(14)
        .background(.quaternary.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.top, 10)
    }
}

// MARK: - Status Banner
struct StatusBanner: View {
    let ok: Bool
    let okText: String
    let warnText: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
            Text(ok ? okText : warnText)
                .font(.subheadline.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(ok ? Color.mNatural.opacity(0.1) : Color.mGiant.opacity(0.1))
        .foregroundColor(ok ? .mNatural : .mGiant)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(ok ? Color.mNatural.opacity(0.25) : Color.mGiant.opacity(0.25), lineWidth: 1)
        )
    }
}

// MARK: - Section Header
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.top, 4)
    }
}
