import 'package:assorted_layout_widgets/assorted_layout_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const double width = 300;
const double height = 200;

/// [count] items of 100 pixels each along the [axis].
List<Widget> items(Axis axis, {int count = 10}) => List.generate(
      count,
      (index) => SizedBox(
        width: axis == Axis.horizontal ? 100 : null,
        height: axis == Axis.vertical ? 100 : null,
        child: Text('$index'),
      ),
    );

/// A [ListView] of [count] items along the [axis], 100 pixels high when horizontal.
Widget list(Axis axis, {required int count}) {
  final listView = ListView(scrollDirection: axis, children: items(axis, count: count));
  return axis == Axis.horizontal ? SizedBox(height: 100, child: listView) : listView;
}

/// Records the values passed to [DetectScroll.onChange].
class Recorder {
  final List<bool> canScrollValues = [];

  void call({required bool canScroll, required double scrollbarWidth}) =>
      canScrollValues.add(canScroll);
}

Future<void> pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, height: height, child: child),
      ),
    ),
  );
  // The first ScrollMetricsNotification is dispatched after the first frame.
  await tester.pump();
}

/// The `canScroll` that descendants of the [DetectScroll] found by [detectScroll]
/// (default: the outermost one) read with `DetectScroll.of(context)`.
bool canScrollOf(WidgetTester tester, {Finder? detectScroll}) {
  final context = tester.element(
    find
        .descendant(
          of: detectScroll ?? find.byType(DetectScroll).first,
          matching: find.byType(Builder),
        )
        .first,
  );
  return DetectScroll.of(context).canScroll;
}

/// Wraps [child] with a [Builder], so that [canScrollOf] has a context to read from.
Widget readable(Widget child) => Builder(builder: (_) => child);

void main() {
  group('Single scrollable', () {
    testWidgets('Content larger than the scrollable: canScroll is true',
        (tester) async {
      final recorder = Recorder();
      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(list(Axis.vertical, count: 10)),
        ),
      );

      expect(canScrollOf(tester), isTrue);
      expect(recorder.canScrollValues, isNotEmpty);
      expect(recorder.canScrollValues, everyElement(isTrue));
    });

    testWidgets('Content that fits the scrollable: canScroll is false', (tester) async {
      final recorder = Recorder();
      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(list(Axis.vertical, count: 1)),
        ),
      );

      expect(canScrollOf(tester), isFalse);
      expect(recorder.canScrollValues, isNotEmpty);
      expect(recorder.canScrollValues, everyElement(isFalse));
    });

    testWidgets('Horizontal scrollable', (tester) async {
      await pump(
        tester,
        DetectScroll(child: readable(list(Axis.horizontal, count: 10))),
      );
      expect(canScrollOf(tester), isTrue);

      await pump(
        tester,
        DetectScroll(child: readable(list(Axis.horizontal, count: 1))),
      );
      expect(canScrollOf(tester), isFalse);
    });

    testWidgets('canScroll follows the content when it grows and shrinks',
        (tester) async {
      final recorder = Recorder();
      final count = ValueNotifier<int>(1);
      addTearDown(count.dispose);

      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(ValueListenableBuilder<int>(
            valueListenable: count,
            builder: (_, value, __) => list(Axis.vertical, count: value),
          )),
        ),
      );
      expect(canScrollOf(tester), isFalse);
      expect(recorder.canScrollValues.last, isFalse);

      count.value = 10;
      await tester.pump();
      await tester.pump();
      expect(canScrollOf(tester), isTrue);
      expect(recorder.canScrollValues.last, isTrue);

      count.value = 1;
      await tester.pump();
      await tester.pump();
      expect(canScrollOf(tester), isFalse);
      expect(recorder.canScrollValues.last, isFalse);
    });

    testWidgets('A scrollable further below in the tree is still detected',
        (tester) async {
      await pump(
        tester,
        DetectScroll(
          child: readable(Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Expanded(child: list(Axis.vertical, count: 10)),
              ],
            ),
          )),
        ),
      );

      expect(canScrollOf(tester), isTrue);
    });
  });

  group('Nested scrollables', () {
    testWidgets(
        'Outer list can scroll: a nested list that stops overflowing '
        "doesn't set canScroll to false", (tester) async {
      final recorder = Recorder();
      final innerCount = ValueNotifier<int>(10);
      addTearDown(innerCount.dispose);

      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(ListView(
            children: [
              ValueListenableBuilder<int>(
                valueListenable: innerCount,
                builder: (_, value, __) => list(Axis.horizontal, count: value),
              ),
              ...items(Axis.vertical, count: 10),
            ],
          )),
        ),
      );
      expect(canScrollOf(tester), isTrue);
      expect(recorder.canScrollValues, everyElement(isTrue));

      // The nested horizontal list no longer overflows.
      innerCount.value = 1;
      await tester.pump();
      await tester.pump();

      // The outer list can still scroll.
      expect(canScrollOf(tester), isTrue);
      expect(recorder.canScrollValues, everyElement(isTrue));
    });

    testWidgets(
        "Outer list can't scroll: a nested list that overflows "
        "doesn't set canScroll to true", (tester) async {
      final recorder = Recorder();
      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(ListView(
            children: [list(Axis.horizontal, count: 10)],
          )),
        ),
      );

      expect(canScrollOf(tester), isFalse);
      expect(recorder.canScrollValues, isNotEmpty);
      expect(recorder.canScrollValues, everyElement(isFalse));
    });

    testWidgets('Inverse nesting: a vertical list inside a horizontal list',
        (tester) async {
      final recorder = Recorder();
      await pump(
        tester,
        DetectScroll(
          onChange: recorder.call,
          child: readable(ListView(
            scrollDirection: Axis.horizontal,
            children: [
              SizedBox(width: 100, child: list(Axis.vertical, count: 10)),
            ],
          )),
        ),
      );

      expect(canScrollOf(tester), isFalse);
      expect(recorder.canScrollValues, isNotEmpty);
      expect(recorder.canScrollValues, everyElement(isFalse));
    });

    testWidgets(
        'An inner DetectScroll detects the nested list, '
        'and the outer one is unaffected', (tester) async {
      final outer = Recorder();
      final inner = Recorder();
      final innerDetectScroll = GlobalKey();

      await pump(
        tester,
        DetectScroll(
          onChange: outer.call,
          child: readable(ListView(
            children: [
              DetectScroll(
                key: innerDetectScroll,
                onChange: inner.call,
                child: readable(list(Axis.horizontal, count: 10)),
              ),
            ],
          )),
        ),
      );

      expect(canScrollOf(tester), isFalse);
      expect(outer.canScrollValues, isNotEmpty);
      expect(outer.canScrollValues, everyElement(isFalse));

      expect(canScrollOf(tester, detectScroll: find.byKey(innerDetectScroll)), isTrue);
      expect(inner.canScrollValues, isNotEmpty);
      expect(inner.canScrollValues, everyElement(isTrue));
    });
  });
}
