import SwiftUI

enum Theme {
    enum Colors {
        static let primary = Color("Primary", bundle: nil)
        static let secondary = Color("Secondary", bundle: nil)
        static let accent = Color("Accent", bundle: nil)
        static let background = Color("Background", bundle: nil)
        static let surface = Color("Surface", bundle: nil)
        static let error = Color("Error", bundle: nil)
        static let success = Color("Success", bundle: nil)
        static let warning = Color("Warning", bundle: nil)

        // Fallback colors if asset catalog colors don't exist
        static let primaryFallback = Color(red: 0.2, green: 0.4, blue: 0.8)
        static let secondaryFallback = Color(red: 0.5, green: 0.5, blue: 0.5)
        static let accentFallback = Color(red: 1.0, green: 0.6, blue: 0.0)
        static let errorFallback = Color.red
        static let successFallback = Color.green
        static let warningFallback = Color.orange
    }

    enum Typography {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 28, weight: .semibold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .medium, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption = Font.system(size: 12, weight: .regular, design: .rounded)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    enum CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xlarge: CGFloat = 24
    }

    enum Shadows {
        static let small = Shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        static let medium = Shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        static let large = Shadow(color: .black.opacity(0.2), radius: 16, x: 0, y: 8)

        struct Shadow {
            let color: Color
            let radius: CGFloat
            let x: CGFloat
            let y: CGFloat
        }
    }

    enum Animation {
        static let quick = SwiftUI.Animation.easeInOut(duration: 0.2)
        static let standard = SwiftUI.Animation.easeInOut(duration: 0.3)
        static let slow = SwiftUI.Animation.easeInOut(duration: 0.5)
        static let spring = SwiftUI.Animation.spring(response: 0.3, dampingFraction: 0.7)
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .background(Color(UIColor.systemBackground))
            .cornerRadius(Theme.CornerRadius.medium)
            .shadow(color: Theme.Shadows.small.color,
                    radius: Theme.Shadows.small.radius,
                    x: Theme.Shadows.small.x,
                    y: Theme.Shadows.small.y)
    }

    func primaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Theme.Colors.primary)
            .cornerRadius(Theme.CornerRadius.medium)
    }

    func secondaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.headline)
            .foregroundColor(Theme.Colors.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color(UIColor.secondarySystemBackground))
            .cornerRadius(Theme.CornerRadius.medium)
    }
}
