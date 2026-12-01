import AlarmKit
import SwiftUI

@MainActor
@Observable
final class AlarmStore {
    private(set) var alarms: [AlarmItem] = []
    var authorized = false
    var errorMessage: String?

    private let key = "alarmas.guardadas"
    private let manager = AlarmManager.shared

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([AlarmItem].self, from: data) {
            alarms = saved
        }
        authorized = manager.authorizationState == .authorized
        Task { await observeSystemAlarms() }
    }

    // MARK: Permiso

    func requestAuthorization() async -> Bool {
        switch manager.authorizationState {
        case .authorized:
            authorized = true
        case .notDetermined:
            authorized = ((try? await manager.requestAuthorization()) == .authorized)
        default:
            authorized = false
        }
        if !authorized {
            errorMessage = "Activa las alarmas en Ajustes > Alarma Fuerte para que puedan sonar."
        }
        return authorized
    }

    // MARK: CRUD

    func save(_ item: AlarmItem) async {
        if let i = alarms.firstIndex(where: { $0.id == item.id }) {
            alarms[i] = item
        } else {
            alarms.append(item)
        }
        alarms.sort { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
        persist()
        await sync(item)
    }

    func delete(_ item: AlarmItem) {
        try? manager.cancel(id: item.id)
        alarms.removeAll { $0.id == item.id }
        persist()
    }

    func setEnabled(_ item: AlarmItem, _ on: Bool) async {
        var copy = item
        copy.isEnabled = on
        await save(copy)
    }

    // MARK: AlarmKit

    private func sync(_ item: AlarmItem) async {
        try? manager.cancel(id: item.id)
        guard item.isEnabled else { return }
        guard await requestAuthorization() else { return }

        let stop = AlarmButton(text: "Apagar", textColor: .white, systemImageName: "stop.fill")
        let snooze = AlarmButton(text: "Posponer \(item.snoozeMinutes) min",
                                 textColor: .white, systemImageName: "zzz")

        let alert = AlarmPresentation.Alert(
            title: LocalizedStringResource(stringLiteral: "\(item.emoji) \(item.label)"),
            stopButton: stop,
            secondaryButton: item.snoozeEnabled ? snooze : nil,
            secondaryButtonBehavior: item.snoozeEnabled ? .countdown : nil
        )
        let countdown = AlarmPresentation.Countdown(
            title: "Pospuesta",
            pauseButton: AlarmButton(text: "Pausar", textColor: .white, systemImageName: "pause.fill")
        )
        let paused = AlarmPresentation.Paused(
            title: "En pausa",
            resumeButton: AlarmButton(text: "Seguir", textColor: .white, systemImageName: "play.fill")
        )
        let attributes = AlarmAttributes<AlarmData>(
            presentation: AlarmPresentation(alert: alert, countdown: countdown, paused: paused),
            metadata: AlarmData(label: item.label, emoji: item.emoji),
            tintColor: item.tint.color
        )

        let repeats: Alarm.Schedule.Relative.Recurrence = item.weekdays.isEmpty
            ? .never
            : .weekly(item.weekdays.sorted().compactMap(Self.weekday))
        let schedule = Alarm.Schedule.relative(.init(
            time: .init(hour: item.hour, minute: item.minute),
            repeats: repeats
        ))

        let sound: AlertConfiguration.AlertSound = item.sound.fileName.map { .named($0) } ?? .default

        let config = AlarmManager.AlarmConfiguration(
            countdownDuration: item.snoozeEnabled
                ? Alarm.CountdownDuration(preAlert: nil, postAlert: TimeInterval(item.snoozeMinutes * 60))
                : nil,
            schedule: schedule,
            attributes: attributes,
            sound: sound
        )

        do {
            _ = try await manager.schedule(id: item.id, configuration: config)
        } catch {
            errorMessage = "No se pudo programar la alarma: \(error.localizedDescription)"
        }
    }

    /// Las alarmas de "una vez" se desactivan solas cuando el sistema las quita.
    private func observeSystemAlarms() async {
        for await systemAlarms in manager.alarmUpdates {
            let activeIDs = Set(systemAlarms.map(\.id))
            var changed = false
            for i in alarms.indices where alarms[i].isEnabled && alarms[i].weekdays.isEmpty
                && !activeIDs.contains(alarms[i].id) {
                alarms[i].isEnabled = false
                changed = true
            }
            if changed { persist() }
        }
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private static func weekday(_ n: Int) -> Locale.Weekday? {
        [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday][safe: n - 1]
    }
}

private extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}
