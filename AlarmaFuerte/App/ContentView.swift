import SwiftUI

struct ContentView: View {
    @Environment(AlarmStore.self) private var store
    @State private var editing: AlarmItem?

    var body: some View {
        NavigationStack {
            List {
                if !store.authorized {
                    Section {
                        Button {
                            Task { _ = await store.requestAuthorization() }
                        } label: {
                            Label("Permitir alarmas fuertes", systemImage: "speaker.wave.3.fill")
                        }
                    } footer: {
                        Text("Necesario para que suenen con el iPhone bloqueado o en silencio.")
                    }
                }

                ForEach(store.alarms) { alarm in
                    AlarmRow(alarm: alarm)
                        .contentShape(Rectangle())
                        .onTapGesture { editing = alarm }
                        .swipeActions {
                            Button(role: .destructive) { store.delete(alarm) } label: {
                                Label("Borrar", systemImage: "trash")
                            }
                        }
                }

                if store.alarms.isEmpty {
                    ContentUnavailableView("Sin alarmas", systemImage: "alarm",
                        description: Text("Toca + para crear tu primera alarma."))
                }

                Section {
                    Label("Sube el volumen en Ajustes > Sonidos y vibraciones > Tonos y alertas, al máximo.",
                          systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Alarmas")
            .toolbar {
                Button { editing = AlarmItem() } label: { Image(systemName: "plus") }
            }
            .sheet(item: $editing) { item in
                AlarmEditorView(alarm: item, isNew: !store.alarms.contains { $0.id == item.id })
            }
            .alert("Aviso", isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } })
            ) { Button("OK") {} } message: { Text(store.errorMessage ?? "") }
        }
    }
}

struct AlarmRow: View {
    @Environment(AlarmStore.self) private var store
    let alarm: AlarmItem

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(alarm.timeText)
                    .font(.system(size: 52, weight: .light, design: .rounded))
                    .monospacedDigit()
                Text("\(alarm.emoji) \(alarm.label) · \(alarm.repeatText)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .opacity(alarm.isEnabled ? 1 : 0.4)
            Spacer()
            Toggle("", isOn: Binding(
                get: { alarm.isEnabled },
                set: { on in Task { await store.setEnabled(alarm, on) } }
            ))
            .labelsHidden()
            .tint(alarm.tint.color)
        }
        .padding(.vertical, 4)
    }
}
