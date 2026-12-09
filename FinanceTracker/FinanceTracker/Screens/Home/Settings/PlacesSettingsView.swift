// ./FinanceTracker/FinanceTracker/Screens/Home/Settings/PlacesSettingsView.swift

import SwiftUI



struct PlacesSettingsView: View {
    let data: DataModule


    @State private var newFrom = ""
    @State private var newTo = ""
    @State private var newBank = ""


    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
                Text("Places")
                    .font(AppTheme.Font.screenTitle)
                    .fontWeight(.bold)

                section(
                    title: "From",
                    items: data.placeStore.from,
                    newValue: $newFrom,
                    onAdd: {
                        data.addFrom(newFrom); newFrom = ""
                    },
                    onDelete: data.removeFrom
                )

                section(
                    title: "To",
                    items: data.placeStore.to,
                    newValue: $newTo,
                    onAdd: {
                        data.addTo(newTo); newTo = ""
                    },
                    onDelete: data.removeTo
                )

                section(
                    title: "Banks",
                    items: data.placeStore.banks,
                    newValue: $newBank,
                    onAdd: {
                        data.addBank(newBank); newBank = ""
                    },
                    onDelete: data.removeBank
                )
            }
            .padding()
        }
    }


    @ViewBuilder
    private func section(title: String, items: [String], newValue: Binding<String>, onAdd: @escaping () -> Void, onDelete: @escaping (IndexSet) -> Void)
        -> some View
    {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Text(title)
                .font(AppTheme.Font.sectionTitle)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    if index > 0 {
                        Divider()
                    }
                    HStack {
                        Text(item)
                            .foregroundStyle(AppTheme.Color.textPrimary)
                        Spacer()
                        Button {
                            onDelete(IndexSet(integer: index))
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.vertical, AppTheme.Spacing.md)
                }

                if !items.isEmpty {
                    Divider()
                }

                HStack {
                    TextField("Add \(title.lowercased())…", text: newValue)
                        .foregroundStyle(AppTheme.Color.textPrimary)
                    Spacer()
                    Button(action: onAdd) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(.green)
                    }
                    .buttonStyle(.plain)
                    .disabled(newValue.wrappedValue.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .background(AppTheme.Color.surface)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
        }
    }
}
