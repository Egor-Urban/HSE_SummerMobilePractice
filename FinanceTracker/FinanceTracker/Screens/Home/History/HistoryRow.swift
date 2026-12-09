// ./FinanceTracker/FinanceTracker/Screens/Home/History/HistoryRow.swift

import SwiftUI



struct HistoryRow: View {
    @GestureState private var isPressed = false
    let transaction: Transaction
    let onTap: (UUID) -> Void


    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd.MM.yy"

        return f
    }()


    private var icon: String {
        switch transaction.type {
        case .receipt: return "arrowshape.down.fill"
        case .waste: return "arrowshape.up.fill"
        case .selfAccount: return "repeat.circle.fill"
        }
    }


    private var icon_color: Color {
        switch transaction.type {
        case .receipt: return AppTheme.Color.success
        case .waste: return AppTheme.Color.danger
        case .selfAccount: return AppTheme.Color.warning
        }
    }


    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Circle()
                .fill(icon_color)
                .frame(width: 30, height: 30)
                .overlay {
                    Image(systemName: icon)
                        .font(.callout)
                        .foregroundStyle(.white)
                }

            HStack {
                Text(Self.formatter.string(from: transaction.date))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.secondary)

                HStack(spacing: 0) {

                    Text(transaction.from ?? "")
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(width: 65, alignment: .trailing)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.secondary)

                    Text("—")
                        .frame(width: 20, alignment: .center)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.secondary)

                    Text(transaction.to ?? "")
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(width: 65, alignment: .leading)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.secondary)
                }

                Text("\(Int(transaction.sum)) ₽")
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .font(.system(size: 13))
                    .foregroundStyle(AppTheme.Color.accent)

            }

            Spacer()

        }
        .padding(.vertical, 5)
        .padding(.horizontal, 10)
        .contentShape(Rectangle())
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .opacity(isPressed ? 0.7 : 1.0)
        .animation(.easeOut(duration: 0.12), value: isPressed)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .updating($isPressed) { _, state, _ in
                    state = true
                }
                .onEnded { _ in
                    onTap(transaction.id)
                }
        )
    }

}
