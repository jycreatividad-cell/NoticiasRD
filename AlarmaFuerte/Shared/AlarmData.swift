import AlarmKit
import SwiftUI

/// Datos extra que viajan con cada alarma (se ven en la pantalla bloqueada / Dynamic Island).
struct AlarmData: AlarmMetadata {
    var label: String
    var emoji: String
}
