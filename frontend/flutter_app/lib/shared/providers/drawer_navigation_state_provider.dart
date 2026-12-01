import 'package:flutter_riverpod/flutter_riverpod.dart';

class DrawerNavigationState {
  const DrawerNavigationState({
    this.expandedSections = const <String, bool>{},
    this.scrollOffset = 0,
  });

  final Map<String, bool> expandedSections;
  final double scrollOffset;

  bool isExpanded(String sectionKey) => expandedSections[sectionKey] ?? false;

  DrawerNavigationState copyWith({
    Map<String, bool>? expandedSections,
    double? scrollOffset,
  }) {
    return DrawerNavigationState(
      expandedSections: expandedSections ?? this.expandedSections,
      scrollOffset: scrollOffset ?? this.scrollOffset,
    );
  }
}

class DrawerNavigationNotifier extends Notifier<DrawerNavigationState> {
  @override
  DrawerNavigationState build() => const DrawerNavigationState();

  void setSectionExpanded(String sectionKey, bool expanded) {
    if (state.isExpanded(sectionKey) == expanded) return;
    state = state.copyWith(
      expandedSections: <String, bool>{
        ...state.expandedSections,
        sectionKey: expanded,
      },
    );
  }

  void setAllSectionsExpanded(Iterable<String> sectionKeys, bool expanded) {
    state = state.copyWith(
      expandedSections: <String, bool>{
        ...state.expandedSections,
        for (final sectionKey in sectionKeys) sectionKey: expanded,
      },
    );
  }

  void rememberScrollOffset(double offset) {
    final safeOffset = offset.isFinite && offset > 0 ? offset : 0.0;
    if ((state.scrollOffset - safeOffset).abs() < 0.5) return;
    state = state.copyWith(scrollOffset: safeOffset);
  }
}

final tenantDrawerNavigationProvider =
    NotifierProvider<DrawerNavigationNotifier, DrawerNavigationState>(
      DrawerNavigationNotifier.new,
    );

final teacherDrawerNavigationProvider =
    NotifierProvider<DrawerNavigationNotifier, DrawerNavigationState>(
      DrawerNavigationNotifier.new,
    );

final studentDrawerNavigationProvider =
    NotifierProvider<DrawerNavigationNotifier, DrawerNavigationState>(
      DrawerNavigationNotifier.new,
    );
