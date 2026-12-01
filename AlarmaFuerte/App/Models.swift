import SwiftUI

enum AlarmSound: String, Codable, CaseIterable, Identifiable {
    case sirena, pitido, timbre, emergencia, sistema
    var id: String { rawValue }

    var title: String {
        switch self {
        case .sirena: "Sirena"
        case .pitido: "Pitido digital"
        case .timbre: "Timbre clásico"
        case .emergencia: "Emergencia"
        case .sistema: "Sonido del sistema"
        }
    }
    /// Nombre del archivo dentro de la app (nil = sonido por defecto de iOS).
    var fileName: String? { self == .sistema ? nil : "\(rawValue).wav" }
}

enum AlarmTint: String, Codable, CaseIterable, Identifiable {
    case naranja, rojo, azul, verde, morado, rosa
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .naranja: .orange
        case .rojo: .red
        case .azul: .blue
        case .verde: .green
        case .morado: .purple
        case .rosa: .pink
        }
    }
}

struct AlarmItem: Codable, Identifiable, Equatable {
    var id = UUID()
    var hour = 7
    var minute = 0
    var label = "Alarma"
    var emoji = "⏰"
    /// 1 = domingo ... 7 = sábado (como Calendar). Vacío = una sola vez.
    var weekdays: Set<Int> = []
    var sound: AlarmSound = .sirena
    var snoozeMinutes = 5
    var snoozeEnabled = true
    var tint: AlarmTint = .naranja
    var isEnabled = true

    var timeText: String { String(format: "%02d:%02d", hour, minute) }

    var date: Date {
        get { Calendar.current.date(from: DateComponents(hour: hour, minute: minute)) ?? .now }
        set {
            let c = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = c.hour ?? 7; minute = c.minute ?? 0
        }
    }

    var repeatText: String {
        if weekdays.isEmpty { return "Una vez" }
        if weekdays.count == 7 { return "Todos los días" }
        if weekdays == [2, 3, 4, 5, 6] { return "Lunes a viernes" }
        if weekdays == [1, 7] { return "Fines de semana" }
        let s = ["D", "L", "M", "X", "J", "V", "S"]
        return weekdays.sorted().map { s[$0 - 1] }.joined(separator: " ")
    }
}
