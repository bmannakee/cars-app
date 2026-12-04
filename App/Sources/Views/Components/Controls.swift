import CarsCore
import SwiftUI
import UIKit

/// A crisp Nightpass-style collapsible section whose contents slide smoothly without jumping.
struct Collapsible<Content: View>: View {
    let title: String
    var count: Int? = nil
    @Binding var isExpanded: Bool
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Text(title)
                        .font(.subheadline.bold())
                        .foregroundStyle(Theme.cream)
                    if let count {
                        Text("\(count)")
                            .font(.caption2.bold())
                            .monospacedDigit()
                            .foregroundStyle(Theme.muted)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Theme.panelElevated, in: Capsule())
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.bold())
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                content()
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .clipped()
    }
}

/// Compact pill showing overdue / due soon / good / unscheduled status.
struct UrgencyBadge: View {
    let urgency: UrgencyLevel
    var compact: Bool = false

    var body: some View {
        let color = Theme.color(for: urgency)
        HStack(spacing: 4) {
            Image(systemName: Theme.symbol(for: urgency))
                .font(.caption2.weight(.semibold))
            if !compact {
                Text(urgency.label)
                    .font(.caption2.bold())
            }
        }
        .foregroundStyle(color)
        .padding(.horizontal, compact ? 6 : 8)
        .padding(.vertical, 3)
        .background(color.opacity(0.16), in: Capsule())
        .overlay(Capsule().stroke(color.opacity(0.45), lineWidth: 0.75))
    }
}

/// Nightpass-style gold/sky caption header above a card or section.
struct SectionLabel: View {
    let text: String
    var color: Color = Theme.gold

    init(_ text: String, color: Color = Theme.gold) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(.caption.bold())
            .tracking(0.6)
            .foregroundStyle(color)
    }
}

/// Styled license plate chip in crisp monospace.
struct PlateChip: View {
    let plate: String
    let state: String

    var body: some View {
        let cleanPlate = plate.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let cleanState = state.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if !cleanPlate.isEmpty {
            HStack(spacing: 5) {
                if !cleanState.isEmpty {
                    Text(cleanState)
                        .font(.caption2.bold())
                        .foregroundStyle(Theme.gold)
                }
                Text(cleanPlate)
                    .font(.caption.monospaced().bold())
                    .foregroundStyle(Theme.cream)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Theme.ground, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .stroke(Theme.line, lineWidth: 1)
            )
        }
    }
}

/// Key-value row with optional tap-to-copy feedback (ideal for VINs, policy numbers, plates).
struct CopyableRow: View {
    let label: String
    let value: String
    var monospaced: Bool = false
    var allowCopy: Bool = true

    @State private var copied = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: 92, alignment: .leading)

            Spacer(minLength: 8)

            if allowCopy && !value.isEmpty {
                Button {
                    UIPasteboard.general.string = value
                    withAnimation(.easeInOut(duration: 0.2)) { copied = true }
                    Task {
                        try? await Task.sleep(for: .seconds(1.5))
                        withAnimation(.easeInOut(duration: 0.2)) { copied = false }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Text(value)
                            .font(monospaced ? .subheadline.monospaced() : .subheadline)
                            .monospacedDigit()
                            .foregroundStyle(Theme.cream)
                            .multilineTextAlignment(.trailing)
                            .textSelection(.enabled)
                        Image(systemName: copied ? "checkmark" : "doc.on.doc")
                            .font(.caption)
                            .foregroundStyle(copied ? Theme.ok : Theme.sky)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(label): \(value)")
                .accessibilityHint("Tap to copy")
            } else {
                Text(value.isEmpty ? "—" : value)
                    .font(monospaced ? .subheadline.monospaced() : .subheadline)
                    .monospacedDigit()
                    .foregroundStyle(value.isEmpty ? Theme.muted : Theme.cream)
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}

/// Key-value row for phone numbers with direct tap-to-call support.
struct PhoneRow: View {
    let label: String
    let phone: String

    var body: some View {
        let digits = phone.filter { $0.isNumber || $0 == "+" }
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(Theme.muted)
                .frame(minWidth: 92, alignment: .leading)
            Spacer(minLength: 8)
            if !digits.isEmpty, let url = URL(string: "tel://\(digits)") {
                Link(destination: url) {
                    HStack(spacing: 6) {
                        Text(phone)
                            .font(.subheadline)
                            .monospacedDigit()
                        Image(systemName: "phone.fill")
                            .font(.caption)
                    }
                    .foregroundStyle(Theme.sky)
                }
            } else {
                Text(phone.isEmpty ? "—" : phone)
                    .font(.subheadline)
                    .foregroundStyle(Theme.muted)
            }
        }
    }
}

/// A line of explanation with a button that opens this app's page in the iOS Settings app.
struct SettingsNote: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .font(.caption)
                .foregroundStyle(Theme.muted)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.caption.bold())
            .foregroundStyle(Theme.gold)
        }
    }
}
