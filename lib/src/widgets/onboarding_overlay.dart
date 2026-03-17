import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../models/checklist.dart';
import '../models/onboarding_progress.dart';
import '../l10n.dart';
import '../onboarding/onboarding_keys.dart';
import '../screens/edit_screen.dart';
import '../screens/run_screen.dart';
import '../state/app_state.dart';

class OnboardingOverlay extends StatefulWidget {
  const OnboardingOverlay({
    super.key,
    required this.state,
    required this.navigatorKey,
  });

  final AppState state;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<OnboardingOverlay> createState() => _OnboardingOverlayState();
}

class _OnboardingOverlayState extends State<OnboardingOverlay> {
  static const _onboardingChecklistId = 'leave-home';
  bool _isRefreshScheduled = false;
  bool _isActivatingSemanticAction = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final l10n = context.l10n;
        final overlayContent = _contentFor(widget.state.onboardingStep, l10n);
        final semanticAction = _semanticActionForCurrentStep(l10n);
        final spotlightRect = _boundedRect(
          rect: _spotlightRectForCurrentStep(),
          bounds: Offset.zero & constraints.biggest,
        );
        _scheduleRefreshIfNeeded(spotlightRect);

        return Stack(
          key: const ValueKey<String>('onboarding-overlay'),
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _OnboardingScrimPainter(
                    spotlightRect: spotlightRect,
                  ),
                ),
              ),
            ),
            ..._buildInteractionBlockers(
              bounds: Offset.zero & constraints.biggest,
              spotlightRect: spotlightRect,
            ),
            SafeArea(
              child: Align(
                alignment:
                    spotlightRect != null && spotlightRect.center.dy > 320
                    ? Alignment.topCenter
                    : Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Material(
                      color: Colors.transparent,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF8EE),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x2A000000),
                              blurRadius: 28,
                              offset: Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                overlayContent.message,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: const Color(0xFF25321C),
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                              ),
                              if (overlayContent.showsContinueButton) ...[
                                const SizedBox(height: 18),
                                FilledButton(
                                  onPressed:
                                      widget.state.handleReadyStepAcknowledged,
                                  child: Text(l10n.onboardingReadyContinue),
                                ),
                              ],
                              if (semanticAction != null &&
                                  !overlayContent.showsContinueButton)
                                Semantics(
                                  container: true,
                                  button: true,
                                  label: semanticAction.label,
                                  onTap: () async {
                                    await _activateSemanticAction(
                                      semanticAction,
                                    );
                                  },
                                  child: const SizedBox.square(dimension: 1),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Rect? _spotlightRectForCurrentStep() {
    final key = switch (widget.state.onboardingStep) {
      OnboardingStep.welcome => OnboardingKeys.libraryLeaveHomeRow,
      OnboardingStep.checkFirstItem => OnboardingKeys.runFirstItemRow,
      OnboardingStep.uncheckFirstItem => OnboardingKeys.runFirstItemRow,
      OnboardingStep.finishChecklist => OnboardingKeys.runChecklistArea,
      OnboardingStep.readyState => OnboardingKeys.runVerdictBar,
      OnboardingStep.resetChecklist => OnboardingKeys.runResetButton,
      OnboardingStep.backToLibrary => OnboardingKeys.libraryCreateButton,
      OnboardingStep.complete => null,
    };

    if (key == null) {
      return null;
    }

    final context = key.currentContext;
    if (context == null) {
      return null;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return null;
    }

    final origin = renderObject.localToGlobal(Offset.zero);
    const padding = 14.0;
    return Rect.fromLTWH(
      origin.dx - padding,
      origin.dy - padding,
      renderObject.size.width + (padding * 2),
      renderObject.size.height + (padding * 2),
    );
  }

  void _scheduleRefreshIfNeeded(Rect? spotlightRect) {
    if (spotlightRect != null ||
        widget.state.onboardingStep == OnboardingStep.complete ||
        _isRefreshScheduled) {
      return;
    }

    _isRefreshScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      _isRefreshScheduled = false;
      setState(() {});
    });
  }

  Future<void> _activateSemanticAction(_SemanticStepAction action) async {
    if (_isActivatingSemanticAction) {
      return;
    }

    _isActivatingSemanticAction = true;
    try {
      await action.onActivate();
    } finally {
      _isActivatingSemanticAction = false;
    }
  }

  _SemanticStepAction? _semanticActionForCurrentStep(AppLocalizations l10n) {
    final onboardingChecklist = _onboardingChecklist;
    final firstItemId =
        onboardingChecklist == null || onboardingChecklist.items.isEmpty
        ? null
        : onboardingChecklist.items.first.id;

    return switch (widget.state.onboardingStep) {
      OnboardingStep.welcome => _SemanticStepAction(
        label: l10n.onboardingAccessibleWelcomeAction,
        onActivate: () async {
          if (!widget.state.onboardingAllowsChecklistOpen(
            _onboardingChecklistId,
          )) {
            return;
          }

          await widget.state.handleChecklistOpened(_onboardingChecklistId);
          if (widget.state.onboardingStep != OnboardingStep.checkFirstItem) {
            return;
          }

          final navigator = widget.navigatorKey.currentState;
          if (navigator == null) {
            return;
          }

          navigator.push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  const RunScreen(checklistId: _onboardingChecklistId),
            ),
          );
        },
      ),
      OnboardingStep.checkFirstItem when firstItemId != null =>
        _SemanticStepAction(
          label: l10n.onboardingAccessibleFirstCheckAction,
          onActivate: () async {
            await widget.state.toggleItem(_onboardingChecklistId, firstItemId);
          },
        ),
      OnboardingStep.uncheckFirstItem when firstItemId != null =>
        _SemanticStepAction(
          label: l10n.onboardingAccessibleUncheckAction,
          onActivate: () async {
            await widget.state.toggleItem(_onboardingChecklistId, firstItemId);
          },
        ),
      OnboardingStep.finishChecklist when onboardingChecklist != null =>
        _SemanticStepAction(
          label: l10n.onboardingAccessibleFinishListAction,
          onActivate: () async {
            for (final item in onboardingChecklist.items) {
              if (!widget.state.isItemChecked(
                _onboardingChecklistId,
                item.id,
              )) {
                await widget.state.toggleItem(_onboardingChecklistId, item.id);
              }
            }
          },
        ),
      OnboardingStep.readyState => _SemanticStepAction(
        label: l10n.onboardingReadyContinue,
        onActivate: widget.state.handleReadyStepAcknowledged,
      ),
      OnboardingStep.resetChecklist => _SemanticStepAction(
        label: l10n.onboardingAccessibleResetAction,
        onActivate: () async {
          await widget.state.startOver(_onboardingChecklistId);
          final navigator = widget.navigatorKey.currentState;
          if (navigator == null) {
            return;
          }

          navigator.popUntil((route) => route.isFirst);
        },
      ),
      OnboardingStep.backToLibrary => _SemanticStepAction(
        label: l10n.onboardingAccessibleCreateAction,
        onActivate: () async {
          if (!widget.state.onboardingShowsLibraryFab) {
            return;
          }

          final navigator = widget.navigatorKey.currentState;
          if (navigator == null) {
            return;
          }

          navigator.popUntil((route) => route.isFirst);
          await widget.state.handleOnboardingCompleted();
          if (!navigator.mounted || widget.state.isOnboardingActive) {
            return;
          }

          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const EditScreen()),
          );
        },
      ),
      _ => null,
    };
  }

  Checklist? get _onboardingChecklist {
    for (final checklist in widget.state.checklists) {
      if (checklist.id == _onboardingChecklistId) {
        return checklist;
      }
    }

    return null;
  }

  List<Widget> _buildInteractionBlockers({
    required Rect bounds,
    required Rect? spotlightRect,
  }) {
    if (widget.state.onboardingStep == OnboardingStep.backToLibrary) {
      return const [];
    }

    if (spotlightRect == null) {
      return const [Positioned.fill(child: _InteractionBlocker())];
    }

    return [
      if (spotlightRect.top > bounds.top)
        Positioned(
          left: bounds.left,
          top: bounds.top,
          width: bounds.width,
          height: spotlightRect.top - bounds.top,
          child: const _InteractionBlocker(),
        ),
      if (spotlightRect.bottom < bounds.bottom)
        Positioned(
          left: bounds.left,
          top: spotlightRect.bottom,
          width: bounds.width,
          height: bounds.bottom - spotlightRect.bottom,
          child: const _InteractionBlocker(),
        ),
      if (spotlightRect.left > bounds.left)
        Positioned(
          left: bounds.left,
          top: spotlightRect.top,
          width: spotlightRect.left - bounds.left,
          height: spotlightRect.height,
          child: const _InteractionBlocker(),
        ),
      if (spotlightRect.right < bounds.right)
        Positioned(
          left: spotlightRect.right,
          top: spotlightRect.top,
          width: bounds.right - spotlightRect.right,
          height: spotlightRect.height,
          child: const _InteractionBlocker(),
        ),
    ];
  }
}

class _InteractionBlocker extends StatelessWidget {
  const _InteractionBlocker();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: const SizedBox.expand(),
    );
  }
}

class _SemanticStepAction {
  const _SemanticStepAction({required this.label, required this.onActivate});

  final String label;
  final Future<void> Function() onActivate;
}

class _OverlayContent {
  const _OverlayContent({
    required this.message,
    this.showsContinueButton = false,
  });

  final String message;
  final bool showsContinueButton;
}

_OverlayContent _contentFor(OnboardingStep step, AppLocalizations l10n) {
  return switch (step) {
    OnboardingStep.welcome => _OverlayContent(message: l10n.onboardingWelcome),
    OnboardingStep.checkFirstItem => _OverlayContent(
      message: l10n.onboardingFirstCheck,
    ),
    OnboardingStep.uncheckFirstItem => _OverlayContent(
      message: l10n.onboardingUncheck,
    ),
    OnboardingStep.finishChecklist => _OverlayContent(
      message: l10n.onboardingFinishList,
    ),
    OnboardingStep.readyState => _OverlayContent(
      message: l10n.onboardingReadyState,
      showsContinueButton: true,
    ),
    OnboardingStep.resetChecklist => _OverlayContent(
      message: l10n.onboardingResetInstruction,
    ),
    OnboardingStep.backToLibrary => _OverlayContent(
      message: l10n.onboardingFinalPrompt,
    ),
    OnboardingStep.complete => const _OverlayContent(message: ''),
  };
}

class _OnboardingScrimPainter extends CustomPainter {
  const _OnboardingScrimPainter({required this.spotlightRect});

  final Rect? spotlightRect;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPath = Path()..addRect(Offset.zero & size);
    if (spotlightRect != null) {
      overlayPath.addRRect(
        RRect.fromRectAndRadius(spotlightRect!, const Radius.circular(26)),
      );
      overlayPath.fillType = PathFillType.evenOdd;
    }

    canvas.drawPath(overlayPath, Paint()..color = const Color(0xB81B2116));

    if (spotlightRect != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(spotlightRect!, const Radius.circular(26)),
        Paint()
          ..color = const Color(0xFFEFE4C3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OnboardingScrimPainter oldDelegate) {
    return oldDelegate.spotlightRect != spotlightRect;
  }
}

Rect? _boundedRect({required Rect? rect, required Rect bounds}) {
  if (rect == null) {
    return null;
  }

  final clippedRect = Rect.fromLTRB(
    rect.left.clamp(bounds.left, bounds.right),
    rect.top.clamp(bounds.top, bounds.bottom),
    rect.right.clamp(bounds.left, bounds.right),
    rect.bottom.clamp(bounds.top, bounds.bottom),
  );

  if (clippedRect.width <= 0 || clippedRect.height <= 0) {
    return null;
  }

  return clippedRect;
}
