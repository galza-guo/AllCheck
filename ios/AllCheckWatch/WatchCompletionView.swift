import SwiftUI

struct WatchCompletionView: View {
  let message: String
  let onDone: () -> Void

  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  @State private var trailProgress = 0.0
  @State private var showsCheckmark = false
  @State private var showsMessage = false

  var body: some View {
    ZStack {
      Color.black
        .ignoresSafeArea()

      RadialGradient(
        colors: [AllCheckWatchColors.accent.opacity(showsCheckmark ? 0.42 : 0), .clear],
        center: .center,
        startRadius: 5,
        endRadius: 110
      )
      .ignoresSafeArea()

      if !reduceMotion {
        completionTrail
          .padding(3)
          .ignoresSafeArea()
      } else {
        RoundedRectangle(cornerRadius: 38, style: .continuous)
          .stroke(AllCheckWatchColors.glow.opacity(showsCheckmark ? 0.85 : 0), lineWidth: 4)
          .padding(3)
          .ignoresSafeArea()
      }

      VStack(spacing: 10) {
        ZStack {
          Circle()
            .fill(AllCheckWatchColors.accent)
            .frame(width: 58, height: 58)
            .shadow(color: AllCheckWatchColors.glow.opacity(0.7), radius: 12)
          Image(systemName: "checkmark")
            .font(.system(size: 29, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
        }
        .scaleEffect(showsCheckmark ? 1 : 0.5)
        .opacity(showsCheckmark ? 1 : 0)

        Text(message)
          .font(.headline.weight(.bold))
          .multilineTextAlignment(.center)
          .lineLimit(3)
          .minimumScaleFactor(0.65)
          .foregroundStyle(.white)
          .opacity(showsMessage ? 1 : 0)
          .offset(y: showsMessage ? 0 : 6)

        Button("Done", action: onDone)
          .buttonStyle(.borderedProminent)
          .tint(AllCheckWatchColors.accent)
          .opacity(showsMessage ? 1 : 0)
          .disabled(!showsMessage)
      }
      .padding(.horizontal, 18)
    }
    .accessibilityElement(children: .combine)
    .accessibilityLabel(Text(message))
    .onAppear(perform: beginAnimation)
  }

  private var completionTrail: some View {
    ZStack {
      trail
      trail
        .scaleEffect(x: -1, y: 1)
    }
  }

  private var trail: some View {
    RoundedRectangle(cornerRadius: 38, style: .continuous)
      .trim(from: 0, to: trailProgress)
      .stroke(
        AngularGradient(
          colors: [
            .clear,
            AllCheckWatchColors.accent,
            AllCheckWatchColors.gold,
            AllCheckWatchColors.glow,
            .clear,
          ],
          center: .center
        ),
        style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
      )
      .rotationEffect(.degrees(-90))
      .shadow(color: AllCheckWatchColors.glow.opacity(0.8), radius: 6)
  }

  private func beginAnimation() {
    if reduceMotion {
      withAnimation(.easeOut(duration: 0.2)) {
        showsCheckmark = true
        showsMessage = true
      }
      return
    }

    withAnimation(.easeInOut(duration: 0.72)) {
      trailProgress = 0.52
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.52) {
      withAnimation(.spring(response: 0.42, dampingFraction: 0.64)) {
        showsCheckmark = true
      }
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.78) {
      withAnimation(.easeOut(duration: 0.28)) {
        showsMessage = true
      }
    }
  }
}
