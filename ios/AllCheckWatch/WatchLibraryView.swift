import SwiftUI

struct WatchLibraryView: View {
  @ObservedObject var store: WatchChecklistStore
  @State private var checklistToReset: String?

  var body: some View {
    ZStack {
      Group {
        if store.snapshot?.requiresPhoneSetup == true {
          messageView(
            icon: "iphone",
            title: "Finish setup on your iPhone first."
          )
        } else if let checklists = store.snapshot?.checklists, !checklists.isEmpty {
          List(checklists) { checklist in
            NavigationLink {
              WatchChecklistView(store: store, checklistId: checklist.id)
            } label: {
              checklistRow(checklist)
            }
            .buttonStyle(.plain)
            .listRowBackground(Color.clear)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
              Button {
                checklistToReset = checklist.id
              } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
              }
              .tint(AllCheckWatchColors.gold)
            }
          }
          .listStyle(.carousel)
        } else {
          messageView(
            icon: "iphone.and.arrow.forward",
            title: "Open AllCheck on your iPhone to sync."
          )
        }
      }

      if let checklistToReset {
        WatchResetConfirmationView {
          store.resetChecklist(checklistId: checklistToReset)
          self.checklistToReset = nil
        } onCancel: {
          self.checklistToReset = nil
        }
        .zIndex(10)
      }
    }
    .navigationTitle(store.snapshot?.appName ?? "AllCheck")
    .overlay(alignment: .bottom) {
      if store.phoneUnavailable, store.snapshot != nil {
        Label("Waiting for iPhone", systemImage: "iphone.slash")
          .font(.caption2)
          .foregroundStyle(.secondary)
          .padding(.horizontal, 10)
          .padding(.vertical, 5)
          .background(.ultraThinMaterial, in: Capsule())
      }
    }
    .alert("Review changes on iPhone", isPresented: $store.needsReview) {
      Button("Done", role: .cancel) {}
    } message: {
      Text("The list changed before your Watch synced. Check the affected items again.")
    }
    .onAppear {
      store.requestRefresh()
    }
  }

  private func checklistRow(_ checklist: WatchChecklist) -> some View {
    HStack(spacing: 10) {
      progressRing(for: checklist)

      VStack(alignment: .leading, spacing: 2) {
        Text(checklist.title)
          .font(.headline)
          .lineLimit(2)
        if checklist.isReady,
           let date = WatchChecklist.timestampFormatter.date(from: checklist.updatedAt) {
          Text(date, format: .dateTime.month().day().hour().minute())
            .font(.caption2)
            .foregroundStyle(.secondary)
        }
      }
    }
    .padding(.vertical, 3)
    .accessibilityElement(children: .combine)
    .accessibilityValue(Text("\(checklist.checkedCount) / \(checklist.totalCount)"))
  }

  private func progressRing(for checklist: WatchChecklist) -> some View {
    let progress = checklist.totalCount == 0
      ? 0
      : min(1, max(0, Double(checklist.checkedCount) / Double(checklist.totalCount)))

    return ZStack {
      Circle()
        .stroke(Color.white.opacity(0.16), lineWidth: 4)

      Circle()
        .trim(from: 0, to: progress)
        .stroke(
          AngularGradient(
            colors: [AllCheckWatchColors.accent, AllCheckWatchColors.glow, AllCheckWatchColors.gold],
            center: .center
          ),
          style: StrokeStyle(lineWidth: 4, lineCap: .round)
        )
        .rotationEffect(.degrees(-90))
        .shadow(
          color: checklist.isReady ? AllCheckWatchColors.glow.opacity(0.75) : .clear,
          radius: 4
        )

      if checklist.isReady {
        Image(systemName: "checkmark")
          .font(.system(size: 10, weight: .bold))
          .foregroundStyle(AllCheckWatchColors.glow)
      }
    }
    .frame(width: 31, height: 31)
  }

  private func messageView(icon: String, title: LocalizedStringKey) -> some View {
    VStack(spacing: 10) {
      Image(systemName: icon)
        .font(.title2)
        .foregroundStyle(AllCheckWatchColors.glow)
      Text(title)
        .font(.footnote)
        .multilineTextAlignment(.center)
        .foregroundStyle(.secondary)
    }
    .padding(.horizontal, 12)
  }
}
