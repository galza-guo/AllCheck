import SwiftUI

struct WatchChecklistView: View {
  @ObservedObject var store: WatchChecklistStore
  let checklistId: String

  @Environment(\.dismiss) private var dismiss
  @State private var showsCompletion = false
  @State private var completionMessage = ""
  @State private var showsResetConfirmation = false

  var body: some View {
    ZStack {
      if let checklist = store.checklist(id: checklistId) {
        ScrollView {
          VStack(spacing: 6) {
            Text("\(checklist.checkedCount) / \(checklist.totalCount)")
              .font(.caption.monospacedDigit().weight(.semibold))
              .foregroundStyle(checklist.isReady ? AllCheckWatchColors.glow : .secondary)
              .frame(maxWidth: .infinity, alignment: .leading)

            if checklist.isReady {
              Button("Check again") {
                store.resetChecklist(checklistId: checklist.id)
              }
              .tint(AllCheckWatchColors.accent)
            }
            ForEach(checklist.items) { item in
              Button {
                let didComplete = store.setItemChecked(
                  checklistId: checklist.id,
                  itemId: item.id,
                  isChecked: !item.isChecked
                )
                if didComplete {
                  completionMessage = checklist.readyMessage
                  withAnimation(.easeOut(duration: 0.18)) {
                    showsCompletion = true
                  }
                }
              } label: {
                itemRow(
                  item,
                  isPending: store.isPending(
                    checklistId: checklist.id,
                    itemId: item.id
                  )
                )
              }
              .buttonStyle(.plain)
            }

            if checklist.checkedCount > 0 && !checklist.isReady {
              Button {
                showsResetConfirmation = true
              } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                  .frame(maxWidth: .infinity)
              }
              .buttonStyle(.bordered)
              .tint(AllCheckWatchColors.gold)
              .padding(.top, 4)
            }
          }
          .padding(.horizontal, 4)
          .padding(.bottom, 8)
        }
        .navigationTitle(checklist.title)
      } else {
        ProgressView()
      }

      if showsCompletion {
        WatchCompletionView(message: completionMessage) {
          showsCompletion = false
          dismiss()
        }
        .transition(.opacity)
        .zIndex(10)
      }

      if showsResetConfirmation {
        WatchResetConfirmationView {
          store.resetChecklist(checklistId: checklistId)
          showsResetConfirmation = false
        } onCancel: {
          showsResetConfirmation = false
        }
        .zIndex(10)
      }
    }
    .toolbar(showsCompletion || showsResetConfirmation ? .hidden : .visible, for: .navigationBar)
  }

  private func itemRow(_ item: WatchChecklistItem, isPending: Bool) -> some View {
    HStack(spacing: 11) {
      ZStack {
        Circle()
          .fill(item.isChecked ? AllCheckWatchColors.accent : Color.clear)
        Circle()
          .stroke(item.isChecked ? AllCheckWatchColors.accent : Color.secondary, lineWidth: 1.5)
        if item.isChecked {
          Image(systemName: "checkmark")
            .font(.caption.bold())
            .foregroundStyle(.white)
        }
      }
      .frame(width: 27, height: 27)

      Text(item.label)
        .font(.body)
        .foregroundStyle(item.isChecked ? .secondary : .primary)
        .strikethrough(item.isChecked, color: .secondary)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)

      if isPending {
        Image(systemName: "arrow.triangle.2.circlepath")
          .font(.caption2)
          .foregroundStyle(AllCheckWatchColors.gold)
          .accessibilityLabel(Text("Pending"))
      }
    }
    .padding(.horizontal, 12)
    .padding(.vertical, 8)
    .frame(minHeight: 48)
    .contentShape(Rectangle())
    .accessibilityElement(children: .combine)
    .accessibilityValue(item.isChecked ? Text("Checked") : Text("Unchecked"))
  }
}

struct WatchResetConfirmationView: View {
  let onConfirm: () -> Void
  let onCancel: () -> Void

  var body: some View {
    ZStack {
      Color.black.opacity(0.94)
        .ignoresSafeArea()

      VStack(spacing: 18) {
        Text("Reset this checklist?")
          .font(.headline.weight(.semibold))
          .multilineTextAlignment(.center)

        HStack(spacing: 22) {
          confirmationButton(
            systemName: "xmark",
            background: Color.white.opacity(0.14),
            foreground: .white,
            accessibilityLabel: "Cancel",
            action: onCancel
          )

          confirmationButton(
            systemName: "checkmark",
            background: AllCheckWatchColors.accent,
            foreground: .white,
            accessibilityLabel: "Confirm reset",
            action: onConfirm
          )
        }
      }
      .padding(.horizontal, 18)
    }
  }

  private func confirmationButton(
    systemName: String,
    background: Color,
    foreground: Color,
    accessibilityLabel: LocalizedStringKey,
    action: @escaping () -> Void
  ) -> some View {
    Button(action: action) {
      Image(systemName: systemName)
        .font(.system(size: 19, weight: .bold))
        .foregroundStyle(foreground)
        .frame(width: 48, height: 48)
        .background(background, in: Circle())
    }
    .buttonStyle(.plain)
    .accessibilityLabel(Text(accessibilityLabel))
  }
}
