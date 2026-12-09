// ./FinanceTracker/FinanceTracker/Screens/Home/History/EditTransaction/EditTransactionView.swift

import SwiftUI



struct EditTransactionView: View {

    let uuid: UUID?
    let dataModule: DataModule



    @State private var selectedType: TransactionType = .receipt
    @State private var label: String = ""
    @State private var from: String = ""
    @State private var to: String = ""
    @State private var sum: String = ""
    @State private var date: Date = .now

    @State private var places: PlaceStore = PlaceStore(from: [], to: [], banks: [])

    @State private var showDeleteConfirm = false



    private var isEditing: Bool { uuid != nil }

    private var canSave: Bool {

        !sum.trimmingCharacters(in: .whitespaces).isEmpty && Double(sum.replacingOccurrences(of: ",", with: ".")) != nil
    }



    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.xl) {
                    headerSection
                    typePickerSection
                    formSection
                    calendarSection
                    if isEditing {
                        deleteSection
                    }
                    Spacer().frame(height: 90)
                }
                .padding()
            }
            .background(AppTheme.Color.background)

            bottomButtons
        }
        .onAppear {
            places = dataModule.placeStore
            populate_if_editing()
        }
        .confirmationDialog("Delete transaction?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                delete_transaction()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }



    private var headerSection: some View {
        Text("Finance tracker")
            .font(AppTheme.Font.screenTitle)
            .fontWeight(.bold)
    }



    private var typePickerSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(isEditing ? "Edit transaction" : "Add transaction")
                .font(AppTheme.Font.sectionTitle)

            Picker("Type", selection: $selectedType) {
                Text("Receipt").tag(TransactionType.receipt)
                Text("Waste").tag(TransactionType.waste)
                Text("Self-account").tag(TransactionType.selfAccount)
            }
            .pickerStyle(.segmented)
        }
    }



    private var formSection: some View {
        VStack(spacing: 0) {
            form_row(title: "Label:") {
                TextField("", text: $label)
                    .multilineTextAlignment(.trailing)
                    .font(AppTheme.Font.body)
                    .foregroundStyle(AppTheme.Color.textSecondary)
            }

            Divider().padding(.horizontal)

            form_row(title: "From:") {
                menu_picker(selection: $from, options: places.allFrom)
            }

            Divider().padding(.horizontal)

            form_row(title: "To:") {
                menu_picker(selection: $to, options: places.allTo)
            }

            Divider().padding(.horizontal)

            form_row(title: "Sum:") {
                HStack(spacing: 4) {
                    TextField("0", text: $sum)
                        .multilineTextAlignment(.trailing)
                        .font(AppTheme.Font.body)
                        .foregroundStyle(AppTheme.Color.textSecondary)
                    Text("₽")
                        .foregroundStyle(AppTheme.Color.textSecondary)
                        .font(AppTheme.Font.body)
                }
            }
        }
        .background(AppTheme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
    }



    private var calendarSection: some View {
        DatePicker("", selection: $date, displayedComponents: .date)
        .datePickerStyle(.graphical)
        .tint(AppTheme.Color.accent)
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
        .fixedSize(horizontal: false, vertical: true)
    }



    private var deleteSection: some View {
        Button {
            showDeleteConfirm = true
        } label: {
            Text("Delete transaction")
                .font(AppTheme.Font.button)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(AppTheme.Color.danger.opacity(0.10))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
        }
        .foregroundStyle(AppTheme.Color.danger)
    }



    private var bottomButtons: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: AppTheme.Spacing.sm) {
                Button {
                    NavigationManager.shared.navigateBack()
                } label: {
                    Text("Cancel")
                        .font(AppTheme.Font.button)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(AppTheme.Color.surface)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
                }
                .foregroundStyle(AppTheme.Color.textPrimary)

                Button {
                    save_transaction()
                } label: {
                    Text(isEditing ? "Save" : "Add")
                        .font(AppTheme.Font.button)
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .background(
                            canSave
                                ? AppTheme.Color.accent
                                : AppTheme.Color.accent.opacity(0.4)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.standard))
                }
                .foregroundStyle(.white)
                .disabled(!canSave)
            }
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(AppTheme.Color.background)
        }
    }


    @ViewBuilder
    private func menu_picker(selection: Binding<String>, options: [String]) -> some View {
        Menu {
            ForEach(options, id: \.self) { option in
                Button(option) { selection.wrappedValue = option }
            }
        } label: {
            HStack(spacing: 4) {
                Text(selection.wrappedValue.isEmpty ? "Select" : selection.wrappedValue)
                    .foregroundStyle(AppTheme.Color.accent)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundStyle(AppTheme.Color.accent)
            }
        }
    }


    @ViewBuilder
    private func form_row<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(title)
                .font(AppTheme.Font.body)
                .foregroundStyle(AppTheme.Color.textPrimary)
            Spacer()
            content()
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
    }


    private func populate_if_editing() {
        guard
            let id = uuid,
            let tx = dataModule.transactions.first(where: { $0.id == id })
        else {
            from = places.from.first ?? ""
            to = places.to.first ?? ""

            return
        }

        selectedType = tx.type
        label = tx.label
        from = tx.from ?? (places.allFrom.first ?? "")
        to = tx.to ?? (places.allTo.first ?? "")
        sum =
            tx.sum.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(tx.sum))
            : String(tx.sum)
        date = tx.date
    }


    private func save_transaction() {
        guard
            let sumValue = Double(sum.replacingOccurrences(of: ",", with: "."))
        else {
            return
        }

        let trimmed = label.trimmingCharacters(in: .whitespaces)
        let resolvedLabel = trimmed.isEmpty ? selectedType.rawValue : trimmed

        let tx = Transaction(id: uuid ?? UUID(), label: resolvedLabel, type: selectedType, from: from.isEmpty ? nil : from, to: to.isEmpty ? nil : to, sum: sumValue, date: date)

        if isEditing {
            dataModule.updateTransaction(tx)
        } else {
            dataModule.addTransaction(tx)
        }

        NavigationManager.shared.navigateBack()
    }


    private func delete_transaction() {
        guard let id = uuid else {
            return
        }
        dataModule.deleteTransaction(id: id)
        NavigationManager.shared.navigateBack()
    }
}
