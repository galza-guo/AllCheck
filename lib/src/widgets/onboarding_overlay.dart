import 'dart:async';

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

class _OnboardingOverlayState extends State<OnboardingOverlay>
    with SingleTickerProviderStateMixin {
  static const _onboardingChecklistId = 'leave-home';
  static const _backToLibraryDuration = Duration(milliseconds: 900);
  static const _editorCompletionFadeDuration = Duration(milliseconds: 2000);
  bool _isRefreshScheduled = false;
  bool _isActivatingSemanticAction = false;
  OnboardingStep? _lastHandledStep;
  Timer? _autoAdvanceTimer;
  late final AnimationController _fadeOutController;
  late final Animation<double> _overlayOpacity;

  @override
  void initState() {
    super.initState();
    _fadeOutController = AnimationController(
      vsync: this,
      duration: _editorCompletionFadeDuration,
    );
    _overlayOpacity = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(_fadeOutController);
  }

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    _fadeOutController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _syncTimedStepBehavior(widget.state.onboardingStep);
        final l10n = context.l10n;
        final overlayContent = _contentFor(widget.state.onboardingStep, l10n);
        final semanticAction = _semanticActionForCurrentStep(l10n);
        final spotlightRect = _boundedRect(
          rect: _spotlightRectForCurrentStep(),
          bounds: Offset.zero & constraints.biggest,
        );
        final messageAnchorRect = _boundedRect(
          rect: _messageAnchorRectForCurrentStep(spotlightRect),
          bounds: Offset.zero & constraints.biggest,
        );
        _scheduleRefreshIfNeeded(spotlightRect);

        return FadeTransition(
          opacity: _overlayOpacity,
          child: Stack(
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
                child: CustomSingleChildLayout(
                  delegate: _MessageBoxLayoutDelegate(
                    bounds: Offset.zero & constraints.biggest,
                    targetRect: messageAnchorRect,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Material(
                        key: const ValueKey<String>('onboarding-message-box'),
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
                                    onPressed: widget
                                        .state
                                        .handleReadyStepAcknowledged,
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
          ),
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
      OnboardingStep.backToLibrary => null,
      OnboardingStep.createChecklist => OnboardingKeys.libraryCreateButton,
      OnboardingStep.editorCompletion => OnboardingKeys.editTitleRow,
      OnboardingStep.complete => null,
    };

    return _rectForKey(key);
  }

  Rect? _messageAnchorRectForCurrentStep(Rect? spotlightRect) {
    if (spotlightRect == null) {
      return null;
    }

    return switch (widget.state.onboardingStep) {
      OnboardingStep.finishChecklist =>
        _rectForKey(OnboardingKeys.runVerdictBar) ?? spotlightRect,
      OnboardingStep.createChecklist => Rect.fromCenter(
        center: spotlightRect.center,
        width: spotlightRect.width,
        height: spotlightRect.height,
      ),
      _ => spotlightRect,
    };
  }

  Rect? _rectForKey(GlobalKey? key) {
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

  void _syncTimedStepBehavior(OnboardingStep step) {
    if (_lastHandledStep == step) {
      return;
    }

    _lastHandledStep = step;
    _autoAdvanceTimer?.cancel();
    _fadeOutController.stop();
    _fadeOutController.value = 0;

    switch (step) {
      case OnboardingStep.backToLibrary:
        _autoAdvanceTimer = Timer(_backToLibraryDuration, () async {
          if (!mounted) {
            return;
          }

          await widget.state.handleLibraryReturnShown();
        });
      case OnboardingStep.editorCompletion:
        _fadeOutController.forward(from: 0);
        _autoAdvanceTimer = Timer(_editorCompletionFadeDuration, () async {
          if (!mounted) {
            return;
          }

          await widget.state.handleOnboardingCompleted();
        });
      default:
        break;
    }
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
      OnboardingStep.createChecklist => _SemanticStepAction(
        label: l10n.onboardingAccessibleCreateAction,
        onActivate: () async {
          if (!widget.state.onboardingShowsLibraryFab) {
            return;
          }

          final navigator = widget.navigatorKey.currentState;
          if (navigator == null) {
            return;
          }

          await widget.state.handleCreateChecklistOpened();
          if (widget.state.onboardingStep != OnboardingStep.editorCompletion) {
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

class _MessageBoxLayoutDelegate extends SingleChildLayoutDelegate {
  const _MessageBoxLayoutDelegate({
    required this.bounds,
    required this.targetRect,
  });

  static const _safePadding = 24.0;
  static const _gap = 16.0;

  final Rect bounds;
  final Rect? targetRect;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints.loose(
      Size(
        constraints.maxWidth - (_safePadding * 2),
        constraints.maxHeight - (_safePadding * 2),
      ),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    if (targetRect == null) {
      return Offset(
        ((size.width - childSize.width) / 2).clamp(
          _safePadding,
          size.width - childSize.width - _safePadding,
        ),
        size.height - childSize.height - _safePadding,
      );
    }

    final left = (targetRect!.center.dx - (childSize.width / 2)).clamp(
      _safePadding,
      size.width - childSize.width - _safePadding,
    );
    final hasRoomBelow =
        targetRect!.bottom + _gap + childSize.height <=
        size.height - _safePadding;
    final top = hasRoomBelow
        ? targetRect!.bottom + _gap
        : (targetRect!.top - childSize.height - _gap).clamp(
            _safePadding,
            size.height - childSize.height - _safePadding,
          );

    return Offset(left, top);
  }

  @override
  bool shouldRelayout(covariant _MessageBoxLayoutDelegate oldDelegate) {
    return oldDelegate.bounds != bounds || oldDelegate.targetRect != targetRect;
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
      message: l10n.onboardingBackToLibrary,
    ),
    OnboardingStep.createChecklist => _OverlayContent(
      message: l10n.onboardingCreatePrompt,
    ),
    OnboardingStep.editorCompletion => _OverlayContent(
      message: l10n.onboardingFinalFinish,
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
