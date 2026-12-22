//
//  ToolbarAddPalette.swift
//  OmniTAKMobile
//
//  The "add a shortcut" palette opened from the bar's ＋ tile (or while
//  editing). Lists every catalog shortcut not already in the bar, grouped
//  by section. Tapping adds it; the bar updates live behind the sheet.
//  A shortcut whose plugin is switched off in Settings → Plugins (X Voice
//  until the operator turns it on) is listed grayed out with a hint instead
//  of being hidden, and can't be added.
//

import SwiftUI
import UIKit

struct ToolbarAddPalette: View {
    @ObservedObject private var store = ToolbarConfigStore.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                if store.isFull {
                    Section {
                        Label("Toolbar is full (\(ToolbarConfigStore.maxItems) max). Remove a shortcut to add another.",
                              systemImage: "exclamationmark.circle")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }

                section(title: "Screens", items: available(BarItem.destinations))
                section(title: "Map Tools", items: available(BarItem.mapCommands))
                section(title: "More Tools", items: available(BarItem.toolShortcuts))

                Section {
                    Button(role: .destructive) {
                        UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
                        withAnimation { store.resetToDefault() }
                    } label: {
                        Label("Reset to Default Toolbar", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Add Shortcut")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func available(_ group: [BarItem]) -> [BarItem] {
        store.listed(group)
    }

    @ViewBuilder
    private func section(title: String, items: [BarItem]) -> some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { item in
                    let isOff = store.isOffInPlugins(item)
                    Button {
                        guard !store.isFull, !isOff else { return }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            store.add(item.id)
                        }
                    } label: {
                        HStack(spacing: 14) {
                            IconImage(name: item.icon, size: 18)
                                .foregroundColor(item.tint)
                                .frame(width: 30)
                            // Reuse the bar's per-id label keys so the
                            // palette matches the localized bottom bar. L()
                            // is fine here — the sheet is rebuilt on each open
                            // so it resolves to the current language.
                            VStack(alignment: .leading, spacing: 2) {
                                Text(L("bar." + item.id))
                                    .foregroundColor(isOff ? .secondary : .primary)
                                if isOff {
                                    Text("Enable \(L("bar." + item.id)) in Settings → Plugins")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                            Spacer()
                            Image(systemName: (store.isFull || isOff) ? "circle.slash" : "plus.circle.fill")
                                .foregroundColor((store.isFull || isOff) ? .secondary : item.tint)
                        }
                        .opacity(isOff ? 0.5 : 1)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(store.isFull || isOff)
                    .accessibilityHint(isOff ? Text("Enable \(L("bar." + item.id)) in Settings → Plugins") : Text(""))
                }
            }
        }
    }
}
