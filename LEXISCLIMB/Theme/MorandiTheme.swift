import SwiftUI

// Morandi Color Palette - Soft, muted, dusty tones
extension Color {
    // Primary Colors
    static let morandiSage = Color(red: 0.65, green: 0.69, blue: 0.63)        // Dusty sage green
    static let morandiRose = Color(red: 0.82, green: 0.71, blue: 0.70)        // Muted dusty rose
    static let morandiBlue = Color(red: 0.68, green: 0.75, blue: 0.78)        // Soft grayish blue
    static let morandiTaupe = Color(red: 0.76, green: 0.71, blue: 0.67)       // Warm taupe
    static let morandiMauve = Color(red: 0.75, green: 0.68, blue: 0.73)       // Dusty mauve
    
    // Background Colors
    static let morandiCream = Color(red: 0.96, green: 0.94, blue: 0.91)       // Warm cream
    static let morandiLinen = Color(red: 0.93, green: 0.91, blue: 0.87)       // Soft linen
    static let morandiMist = Color(red: 0.91, green: 0.92, blue: 0.90)        // Light misty gray
    
    // Accent Colors
    static let morandiTerracotta = Color(red: 0.76, green: 0.58, blue: 0.52)  // Muted terracotta
    static let morandiOlive = Color(red: 0.58, green: 0.60, blue: 0.50)       // Dusty olive
    static let morandiPlum = Color(red: 0.62, green: 0.52, blue: 0.55)        // Muted plum
    
    // Text Colors
    static let morandiCharcoal = Color(red: 0.35, green: 0.33, blue: 0.32)    // Soft charcoal
    static let morandiGray = Color(red: 0.55, green: 0.53, blue: 0.51)        // Warm gray
}

// Custom View Modifiers for Morandi Style
struct MorandiCardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.white.opacity(0.8))
            .cornerRadius(16)
            .shadow(color: Color.morandiCharcoal.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

struct MorandiButtonStyle: ButtonStyle {
    var backgroundColor: Color = .morandiSage
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(backgroundColor.opacity(configuration.isPressed ? 0.7 : 1))
            .foregroundColor(.white)
            .cornerRadius(12)
            .shadow(color: backgroundColor.opacity(0.3), radius: 4, x: 0, y: 2)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct MorandiSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color.morandiLinen.opacity(configuration.isPressed ? 0.5 : 1))
            .foregroundColor(.morandiCharcoal)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.morandiTaupe.opacity(0.5), lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension View {
    func morandiCard() -> some View {
        modifier(MorandiCardStyle())
    }
}