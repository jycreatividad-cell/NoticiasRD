import SwiftUI

struct AlarmEditorView: View {
    @Environment(AlarmStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var alarm: AlarmItem
    let isNew: Bool

    private let days = ["D", "L", "M", "X", "J", "V", "S"]
    private let emojis = ["⏰", "☀️", "💼", "🏋️", "💊", "📚", "🍼", "✈️", "🙏", "🔥"]

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Hora", selection: $alarm.date, displayedComponents: .hourAndMinute)
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .frame(maxWidth: .infinity)

                Section("Repetir") {
                    HStack {
                        ForEach(1...7, id: \.self) { d in
                            let on = alarm.weekdays.contains(d)
                            Button(days[d - 1]) {
                                if on { alarm.weekdays.remove(d) } else { alarm.weekdays.insert(d) }
                            }
                            .buttonStyle(.plain)
                            .frame(width: 36, height: 36)
                            .background(on ? alarm.tint.color : Color.secondary.opacity(0.2), in: Circle())
                            .frame(maxWidth: .infinity)
                        }
                    }
                    Text(alarm.repeatText).foregroundStyle(.secondary)
                }

                Section("Nombre") {
                    TextField("Alarma", text: $alarm.label)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(emojis, id: \.self) { e in
                                Text(e).font(.title)
                                    .padding(6)
                                    .background(alarm.emoji == e ? alarm.tint.color.opacity(0.4) : .clear,
                                                in: RoundedRectangle(cornerRadius: 10))
                                    .onTapGesture { alarm.emoji = e }
                            }
                        }
                    }
                }

                Section("Sonido") {
                    ForEach(AlarmSound.allCases) { s in
                        HStack {
                            Text(s.title)
                            Spacer()
                            if s.fileName != nil {
                                Button { SoundPreview.shared.play(s) } label: {
                                    Image(systemName: "play.circle.fill").font(.title2)
                                }
                                .buttonStyle(.borderless)
                            }
                            Image(systemName: "checkmark")
                                .opacity(alarm.sound == s ? 1 : 0)
                                .foregroundStyle(alarm.tint.color)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { alarm.sound = s }
                    }
                }

                Section("Posponer") {
                    Toggle("Permitir posponer", isOn: $alarm.snoozeEnabled)
                    if alarm.snoozeEnabled {
                        Stepper("\(alarm.snoozeMinutes) minutos", value: $alarm.snoozeMinutes, in: 1...30)
                    }
                }

                Section("Color") {
                    HStack {
                        ForEach(AlarmTint.allCases) { t in
                            Circle().fill(t.color)
                                .frame(width: 32, height: 32)
                                .overlay(Circle().stroke(.white, lineWidth: alarm.tint == t ? 3 : 0))
                                .onTapGesture { alarm.tint = t }
                                .frame(maxWidth: .infinity)
                        }
                    }
                }

                if !isNew {
                    Button("Borrar alarma", role: .destructive) {
                        store.delete(alarm); dismiss()
                    }
                }
            }
            .navigationTitle(isNew ? "Nueva alarma" : "Editar alarma")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        var a = alarm
                        a.isEnabled = true
                        if a.label.trimmingCharacters(in: .whitespaces).isEmpty { a.label = "Alarma" }
                        Task { await store.save(a) }
                        dismiss()
                    }
                }
            }
            .onDisappear { SoundPreview.shared.stop() }
        }
    }
}
