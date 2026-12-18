import 'package:flutter_blueprint/core/widgets/inputs/form_error_scroll_helper.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('FormErrorScrollHelper', () {
    testWidgets(
      'does not scroll when error widget is already visible and focuses input',
      (tester) async {
        final controller = ScrollController();
        final topKey = GlobalKey();
        final focusNode = FocusNode();
        addTearDown(() {
          controller.dispose();
          focusNode.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 400,
                child: ListView(
                  controller: controller,
                  children: <Widget>[
                    SizedBox(
                      key: topKey,
                      height: 80,
                      child: TextField(focusNode: focusNode),
                    ),
                    const SizedBox(height: 800),
                  ],
                ),
              ),
            ),
          ),
        );

        final future = FormErrorScrollHelper.scrollToFirstErrorIfNeeded(
          <FormErrorTarget>[
            FormErrorTarget(hasError: true, key: topKey, focusNode: focusNode),
          ],
          scrollController: controller,
        );
        await tester.pumpAndSettle();
        await future;

        expect(controller.offset, 0);
        expect(focusNode.hasFocus, isTrue);
      },
    );

    testWidgets(
      'scrolls to reveal off-screen top invalid widget and focuses input',
      (tester) async {
        final controller = ScrollController();
        final topKey = GlobalKey();
        final focusNode = FocusNode();
        addTearDown(() {
          controller.dispose();
          focusNode.dispose();
        });

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 300,
                child: ListView(
                  controller: controller,
                  children: <Widget>[
                    SizedBox(
                      key: topKey,
                      height: 80,
                      child: TextField(focusNode: focusNode),
                    ),
                    const SizedBox(height: 900),
                  ],
                ),
              ),
            ),
          ),
        );

        controller.jumpTo(500);
        await tester.pump();

        final future = FormErrorScrollHelper.scrollToFirstErrorIfNeeded(
          <FormErrorTarget>[
            FormErrorTarget(hasError: true, key: topKey, focusNode: focusNode),
          ],
          scrollController: controller,
        );
        await tester.pumpAndSettle();
        await future;

        expect(controller.offset, 0);
        expect(focusNode.hasFocus, isTrue);
      },
    );
  });
}
