import SwiftUI
import UIKit

/*
 Designsprache „Atlas & Tinte“
 Klecks ist ein Tintenklecks – die App sieht deshalb aus wie das Notizbuch eines Entdeckers:
 warmes Papier, tintenblaue Akzente, Serifen-Überschriften, flache Karten mit weichem Schatten,
 Pillen-Knöpfe ohne 3D-Kante und „Stempel“ für Rückmeldungen.
 Fortschritt ist eine Tintenlinie.
 */

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255,
                  green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255,
                  alpha: 1)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            traits.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light)
        })
    }

    /// Dunklere Variante. Nur für feste Farben verwenden.
    func darker(_ amount: CGFloat = 0.18) -> Color {
        let ui = UIColor(self)
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        ui.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        return Color(UIColor(hue: h, saturation: min(1, s + 0.06), brightness: max(0, b - amount), alpha: a))
    }
}

enum Theme {
    // Tinte & Akzente
    static let accent = Color(hex: 0x3B4CCA)      // Tintenblau – Hauptfarbe
    static let accentDeep = Color(hex: 0x27338F)
    static let coral = Color(hex: 0xEE6352)       // Siegellack – falsch, Warnung
    static let mustard = Color(hex: 0xF2B33D)     // Taler, Belohnungen
    static let mustardDeep = Color(hex: 0xB9800F)
    static let mint = Color(hex: 0x1E9E84)        // richtig
    static let plum = Color(hex: 0x7A52C7)
    static let sky = Color(hex: 0x3F9BD8)
    static let rose = Color(hex: 0xE0628C)

    // Fächer
    static let history = Color(hex: 0xC4553C)     // Terrakotta
    static let geography = Color(hex: 0x1C8399)   // Atlas-Petrol
    static let politics = Color(hex: 0x6A4BB4)    // Pflaume

    // Alte Namen, auf die neue Palette abgebildet
    static let green = mint
    static let red = coral
    static let gold = mustard
    static let goldDark = mustardDeep
    static let orange = history
    static let blue = accent
    static let purple = plum
    static let pink = rose
    static let teal = geography

    // Papier & Text
    static let bg = Color.dynamic(light: 0xFAF6EE, dark: 0x14161B)
    static let surface = Color.dynamic(light: 0xFFFFFF, dark: 0x1F222A)
    static let card = Color.dynamic(light: 0xF2ECE0, dark: 0x282C35)
    static let line = Color.dynamic(light: 0xE6DECF, dark: 0x353A45)
    static let ink = Color.dynamic(light: 0x1F2233, dark: 0xEEF0F7)
    static let inkSoft = Color.dynamic(light: 0x767B8E, dark: 0x9BA1B3)
    static let locked = Color.dynamic(light: 0xE4DDCF, dark: 0x343944)
    static let lockedDark = Color.dynamic(light: 0xCFC6B4, dark: 0x2A2E37)
    static let greenSoft = Color.dynamic(light: 0xE3F5EF, dark: 0x173029)
    static let greenText = Color.dynamic(light: 0x157A65, dark: 0x7FDDC4)
    static let redSoft = Color.dynamic(light: 0xFCE7E3, dark: 0x3A2120)
    static let redText = Color.dynamic(light: 0xC23F2F, dark: 0xFF9C8F)
    static let shadow = Color.black.opacity(0.07)
}

extension Font {
    /// Fließtext: SF Pro. Sehr schwere Schnitte werden bewusst auf „bold“ begrenzt.
    static func klecks(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        let w: Font.Weight = (weight == .heavy || weight == .black) ? .bold : weight
        return .system(size: size, weight: w)
    }

    /// Überschriften: New York (Serifenschrift des Systems).
    static func display(_ size: CGFloat, _ weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}
