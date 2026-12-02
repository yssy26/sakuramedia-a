import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuramedia/core/platform/app_platform.dart';
import 'package:sakuramedia/theme.dart';
import 'package:sakuramedia/widgets/base/layout/scrolling/app_desktop_scrollbar.dart';

import '../../../../support/pump_with_providers.dart';

void main() {
  testWidgets('desktop enables interactive Scrollbar and binds controller', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final theme = buildSakuraDesktopThemeData(brightness: Brightness.light);

    await pumpWithProviders(
      tester,
      theme: theme,
      physicalSize: const Size(800, 600),
      home: AppPlatformScope(
        platform: AppPlatform.desktop,
        child: Scaffold(
          body: AppDesktopScrollbar(
            controller: controller,
            child: CustomScrollView(
              controller: controller,
              slivers: const <Widget>[
                SliverToBoxAdapter(child: SizedBox(height: 2400)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    expect(scrollbar.controller, same(controller));
    expect(scrollbar.thumbVisibility, isTrue);
    expect(scrollbar.interactive, isTrue);
    expect(controller.offset, 0);

    // Dragging near the right edge scrolls the attached CustomScrollView.
    await tester.dragFrom(const Offset(796, 80), const Offset(0, 200));
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('mobile scope omits desktop Scrollbar wrapper', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final theme = buildSakuraDesktopThemeData(brightness: Brightness.light);

    await pumpWithProviders(
      tester,
      theme: theme,
      physicalSize: const Size(400, 600),
      home: AppPlatformScope(
        platform: AppPlatform.mobile,
        child: Scaffold(
          body: AppDesktopScrollbar(
            controller: controller,
            child: CustomScrollView(
              controller: controller,
              slivers: const <Widget>[
                SliverToBoxAdapter(child: SizedBox(height: 2400)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scrollbar), findsNothing);
  });

  testWidgets('builder constructor manages controller lifecycle when omitted', (
    tester,
  ) async {
    final theme = buildSakuraDesktopThemeData(brightness: Brightness.dark);

    await pumpWithProviders(
      tester,
      theme: theme,
      physicalSize: const Size(800, 600),
      home: AppPlatformScope(
        platform: AppPlatform.desktop,
        child: Scaffold(
          body: AppDesktopScrollbar.builder(
            builder: (context, controller) => CustomScrollView(
              controller: controller,
              slivers: const <Widget>[
                SliverToBoxAdapter(child: SizedBox(height: 2400)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollbar = tester.widget<Scrollbar>(find.byType(Scrollbar));
    final scrollView = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    expect(scrollbar.controller, isNotNull);
    expect(scrollView.controller, same(scrollbar.controller));
  });
}
