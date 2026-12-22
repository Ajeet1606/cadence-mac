import SwiftUI

struct UrgencyBadge: View {
    let text: String
    let urgency: UrgencyLevel
    var compact: Bool = false

    var body: some View {
        let colors = CadenceTheme.badgeColors(for: urgency)
        Text(text)
            .font(.system(size: compact ? 10.5 : 11.5, weight: .medium))
            .foregroundStyle(colors.fg)
            .padding(.horizontal, compact ? 7 : 9)
            .padding(.vertical, compact ? 2 : 3.5)
            .background(Capsule().fill(colors.bg))
            .fixedSize(horizontal: true, vertical: false)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let caption: String
    let systemImage: String
    var valueColor: Color = CadenceTheme.onSurface
    var captionColor: Color = CadenceTheme.onSurfaceVariant
    var iconColor: Color = CadenceTheme.onSurfaceVariant

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurfaceVariant)
                    .lineLimit(1)
                Spacer()
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(iconColor)
            }

            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text(value)
                    .font(.system(size: 24, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(valueColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Text(caption)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(captionColor)
                    .lineLimit(1)
            }
        }
        .padding(CadenceTheme.spaceLG)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                .fill(CadenceTheme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: CadenceTheme.radiusLG, style: .continuous)
                .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
        )
    }
}

struct CadencePrimaryButtonStyle: ButtonStyle {
    var compact: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 12 : 13, weight: .medium))
            .foregroundStyle(CadenceTheme.onPrimary)
            .padding(.horizontal, compact ? 11 : 14)
            .padding(.vertical, compact ? 5.5 : 7.5)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(CadenceTheme.primary.opacity(configuration.isPressed ? 0.85 : 1.0))
            )
            .scaleEffect(configuration.isPressed ? 0.99 : 1.0)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CadenceSecondaryButtonStyle: ButtonStyle {
    var compact: Bool = false
    var filled: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: compact ? 11.5 : 13, weight: .medium))
            .foregroundStyle(CadenceTheme.onSurface)
            .padding(.horizontal, compact ? 9 : 13)
            .padding(.vertical, compact ? 4.5 : 7)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(
                        configuration.isPressed
                            ? CadenceTheme.containerHigh
                            : (filled ? CadenceTheme.subtleContainer : CadenceTheme.cardBackground)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .strokeBorder(filled ? Color.clear : CadenceTheme.outlineVariant, lineWidth: 1)
            )
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CadenceDestructiveButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(CadenceTheme.onErrorContainer)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(CadenceTheme.errorContainer.opacity(configuration.isPressed ? 0.8 : 1.0))
            )
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct CardSurfaceModifier: ViewModifier {
    var padding: CGFloat = CadenceTheme.spaceLG
    var background: Color = CadenceTheme.cardBackground
    var radius: CGFloat = CadenceTheme.radiusLG

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(background)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(CadenceTheme.outlineVariant, lineWidth: 1)
            )
    }
}

extension View {
    func cadenceCard(
        padding: CGFloat = CadenceTheme.spaceLG,
        background: Color = CadenceTheme.cardBackground,
        radius: CGFloat = CadenceTheme.radiusLG
    ) -> some View {
        modifier(CardSurfaceModifier(padding: padding, background: background, radius: radius))
    }
}

struct StatusCountPill: View {
    let count: Int
    var urgent: Bool = false

    var body: some View {
        Text("\(count)")
            .font(.system(size: 11, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(urgent ? CadenceTheme.onErrorContainer : CadenceTheme.onSurfaceVariant)
            .padding(.horizontal, urgent ? 6.5 : 4)
            .padding(.vertical, urgent ? 1.5 : 0)
            .background(
                Group {
                    if urgent {
                        Capsule().fill(CadenceTheme.errorContainer)
                    } else {
                        Color.clear
                    }
                }
            )
    }
}

struct SectionDivider: View {
    var body: some View {
        Rectangle()
            .fill(CadenceTheme.outlineVariant)
            .frame(height: 1)
    }
}

struct VerticalDivider: View {
    var body: some View {
        Rectangle()
            .fill(CadenceTheme.outlineVariant)
            .frame(width: 1)
    }
}

// MARK: - Custom Cadence Dropdown (Replaces native blue macOS Picker)

struct CadenceDropdown<Value: Hashable>: View {
    @Binding var selection: Value
    let options: [Value]
    let label: (Value) -> String
    var icon: ((Value) -> String)? = nil
    var height: CGFloat = 38
    var fontSize: CGFloat = 13
    var horizontalPadding: CGFloat = 10
    var minMenuWidth: CGFloat? = nil
    var fullWidth: Bool = true
    var fillHeight: Bool = false

    @State private var isOpen = false
    @State private var isHovered = false
    @State private var hoveredOption: Value?
    @State private var triggerWidth: CGFloat = 160

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: 8) {
                if let iconName = icon?(selection) {
                    Image(systemName: iconName)
                        .font(.system(size: fontSize - 0.5, weight: .medium))
                        .foregroundStyle(CadenceTheme.onSurfaceVariant)
                }

                Text(label(selection))
                    .font(.system(size: fontSize, weight: .medium))
                    .foregroundStyle(CadenceTheme.onSurface)
                    .lineLimit(1)

                if fullWidth {
                    Spacer(minLength: 4)
                }

                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isOpen ? CadenceTheme.primary : CadenceTheme.onSurfaceVariant)
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
                    .animation(.easeOut(duration: 0.14), value: isOpen)
            }
            .padding(.horizontal, horizontalPadding)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: height, maxHeight: fillHeight ? .infinity : height)
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { triggerWidth = proxy.size.width }
                        .onChange(of: proxy.size.width) { _, w in triggerWidth = w }
                }
            )
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(isHovered && !isOpen ? CadenceTheme.rowHover : CadenceTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .strokeBorder(
                        isOpen ? CadenceTheme.primary : (isHovered ? CadenceTheme.outline.opacity(0.65) : CadenceTheme.outlineVariant),
                        lineWidth: isOpen ? 1.5 : 1
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            dropdownMenu
        }
    }

    private var dropdownMenu: some View {
        let menuWidth = max(triggerWidth, minMenuWidth ?? 160)
        return VStack(spacing: 2) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection
                let isRowHovered = hoveredOption == option

                Button {
                    selection = option
                    isOpen = false
                } label: {
                    HStack(spacing: 8) {
                        if let iconName = icon?(option) {
                            Image(systemName: iconName)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(isSelected ? CadenceTheme.onPrimaryContainer : CadenceTheme.onSurfaceVariant)
                                .frame(width: 16)
                        }

                        Text(label(option))
                            .font(.system(size: fontSize, weight: isSelected ? .semibold : .regular))
                            .foregroundStyle(isSelected ? CadenceTheme.onPrimaryContainer : CadenceTheme.onSurface)
                            .lineLimit(1)

                        Spacer(minLength: 8)

                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(CadenceTheme.primary)
                        }
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(
                        RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                            .fill(
                                isSelected
                                    ? CadenceTheme.primaryContainer
                                    : (isRowHovered ? CadenceTheme.rowHover : Color.clear)
                            )
                    )
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    hoveredOption = hovering ? option : (hoveredOption == option ? nil : hoveredOption)
                }
            }
        }
        .padding(6)
        .frame(width: menuWidth)
        .background(CadenceTheme.popoverBackground)
    }
}

// MARK: - Custom Cadence Date Field (Replaces native recessed macOS DatePicker field)

struct CadenceDateField: View {
    @Binding var date: Date
    var height: CGFloat = 38

    @State private var isOpen = false
    @State private var isHovered = false

    private var formatted: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: date)
    }

    var body: some View {
        Button {
            isOpen.toggle()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(isOpen ? CadenceTheme.primary : CadenceTheme.onSurfaceVariant)

                Text(formatted)
                    .font(.system(size: 13, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(CadenceTheme.onSurface)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(isOpen ? CadenceTheme.primary : CadenceTheme.onSurfaceVariant)
                    .rotationEffect(.degrees(isOpen ? 180 : 0))
                    .animation(.easeOut(duration: 0.14), value: isOpen)
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
            .background(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .fill(isHovered && !isOpen ? CadenceTheme.rowHover : CadenceTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CadenceTheme.radiusSM, style: .continuous)
                    .strokeBorder(
                        isOpen ? CadenceTheme.primary : (isHovered ? CadenceTheme.outline.opacity(0.65) : CadenceTheme.outlineVariant),
                        lineWidth: isOpen ? 1.5 : 1
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            VStack(spacing: 10) {
                DatePicker("", selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(CadenceTheme.primary)

                SectionDivider()

                HStack {
                    Button("Today") {
                        date = Date()
                    }
                    .buttonStyle(CadenceSecondaryButtonStyle(compact: true))

                    Spacer()

                    Button("Done") {
                        isOpen = false
                    }
                    .buttonStyle(CadencePrimaryButtonStyle(compact: true))
                }
            }
            .padding(12)
            .background(CadenceTheme.popoverBackground)
        }
    }
}
