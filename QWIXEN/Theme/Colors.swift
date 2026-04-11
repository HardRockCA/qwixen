import SwiftUI

struct AppTheme {
    let bg: Color
    let surface: Color
    let surface2: Color
    let surface3: Color
    let border: Color
    let border2: Color
    let t1: Color
    let t2: Color
    let t3: Color
    let t4: Color

    static let dark = AppTheme(
        bg:       Color(hex: "111117"),
        surface:  Color(hex: "18181F"),
        surface2: Color(hex: "1F1F28"),
        surface3: Color(hex: "27272F"),
        border:   Color(hex: "2E2E3A"),
        border2:  Color(hex: "3A3A48"),
        t1: Color(hex: "F4F3FA"),
        t2: Color(hex: "C4C2D4"),
        t3: Color(hex: "8A8898"),
        t4: Color(hex: "55546A")
    )

    static let light = AppTheme(
        bg:       Color(hex: "F0EFE8"),
        surface:  Color(hex: "FAFAF8"),
        surface2: Color(hex: "E8E7E0"),
        surface3: Color(hex: "DDDCD5"),
        border:   Color(hex: "ACACAC"),
        border2:  Color(hex: "8A8A8A"),
        t1: Color(hex: "000000"),
        t2: Color(hex: "1A1A1A"),
        t3: Color(hex: "3A3A3A"),
        t4: Color(hex: "5A5A5A")
    )

    static let oled = AppTheme(
        bg:       Color.black,
        surface:  Color(hex: "0A0A0A"),
        surface2: Color(hex: "111111"),
        surface3: Color(hex: "1A1A1A"),
        border:   Color(hex: "222222"),
        border2:  Color(hex: "2A2A2A"),
        t1: Color(hex: "F4F3FA"),
        t2: Color(hex: "C4C2D4"),
        t3: Color(hex: "8A8898"),
        t4: Color(hex: "55546A")
    )

    static let midnight = AppTheme(
        bg:       Color(hex: "0B1120"),
        surface:  Color(hex: "111B30"),
        surface2: Color(hex: "162040"),
        surface3: Color(hex: "1C2850"),
        border:   Color(hex: "253060"),
        border2:  Color(hex: "304070"),
        t1: Color(hex: "F4F3FA"),
        t2: Color(hex: "C4C2D4"),
        t3: Color(hex: "8A8898"),
        t4: Color(hex: "55546A")
    )

    static let forest = AppTheme(
        bg:       Color(hex: "0C1410"),
        surface:  Color(hex: "121E18"),
        surface2: Color(hex: "182820"),
        surface3: Color(hex: "1E3228"),
        border:   Color(hex: "254030"),
        border2:  Color(hex: "305040"),
        t1: Color(hex: "F4F3FA"),
        t2: Color(hex: "C4C2D4"),
        t3: Color(hex: "8A8898"),
        t4: Color(hex: "55546A")
    )
    
    // High contrast mode for accessibility
    static let highContrastDark = AppTheme(
        bg:       Color.black,
        surface:  Color(hex: "0A0A0A"),
        surface2: Color(hex: "1A1A1A"),
        surface3: Color(hex: "2A2A2A"),
        border:   Color(hex: "555555"),
        border2:  Color(hex: "777777"),
        t1: Color.white,
        t2: Color(hex: "E0E0E0"),
        t3: Color(hex: "BBBBBB"),
        t4: Color(hex: "999999")
    )
    
    static let highContrastLight = AppTheme(
        bg:       Color.white,
        surface:  Color(hex: "F8F8F8"),
        surface2: Color(hex: "F0F0F0"),
        surface3: Color(hex: "E8E8E8"),
        border:   Color(hex: "999999"),
        border2:  Color(hex: "777777"),
        t1: Color.black,
        t2: Color(hex: "222222"),
        t3: Color(hex: "444444"),
        t4: Color(hex: "666666")
    )

    static func theme(for name: String, highContrast: Bool = false) -> AppTheme {
        if highContrast {
            // Use high contrast variants
            switch name {
            case "light":
                return .highContrastLight
            default:
                return .highContrastDark
            }
        }
        
        switch name {
        case "light":    return .light
        case "oled":     return .oled
        case "midnight": return .midnight
        case "forest":   return .forest
        default:         return .dark
        }
    }
}

enum GameColors {
    static let green      = Color(hex: "22C55E")
    static let red        = Color(hex: "EF4444")
    private static let defaultAccent = Color(hex: "A78BFA") // purple
    static var _customAccent: Color?
    static var accent: Color { _customAccent ?? defaultAccent }
    static let greenDim   = Color(hex: "22C55E").opacity(0.14)
    static let greenBorder = Color(hex: "22C55E").opacity(0.35)
    static let redDim     = Color(hex: "EF4444").opacity(0.12)
    static let redBorder  = Color(hex: "EF4444").opacity(0.30)
    
    // High contrast variants
    static func greenHighContrast(_ enabled: Bool) -> Color {
        enabled ? Color(hex: "00DD00") : green
    }
    
    static func redHighContrast(_ enabled: Bool) -> Color {
        enabled ? Color(hex: "FF0000") : red
    }
}

extension Color {
    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: nil)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}

