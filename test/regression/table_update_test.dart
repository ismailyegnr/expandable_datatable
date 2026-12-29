import 'package:expandable_datatable/expandable_datatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Headers and rows are created on every call, like a parent that builds them
// inline in its build method.

List<ExpandableColumn> _headers() => [
      ExpandableColumn<int>(columnTitle: 'ID', columnFlex: 1),
      ExpandableColumn<String>(columnTitle: 'Name', columnFlex: 1),
      ExpandableColumn<String>(columnTitle: 'Extra', columnFlex: 1),
    ];

List<ExpandableRow> _rows(int count) => List.generate(
      count,
      (i) => ExpandableRow(cells: [
        ExpandableCell<int>(columnTitle: 'ID', value: i),
        ExpandableCell<String>(columnTitle: 'Name', value: 'name$i'),
        ExpandableCell<String>(columnTitle: 'Extra', value: 'extra$i'),
      ]),
    );

Widget _table(List<ExpandableRow> rows, {bool multipleExpansion = true}) =>
    MaterialApp(
      home: Scaffold(
        body: ExpandableDataTable(
          headers: _headers(),
          rows: rows,
          visibleColumnCount: 2,
          multipleExpansion: multipleExpansion,
        ),
      ),
    );

double _left(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dx;

void main() {
  group('rows shrink while a later page is displayed', () {
    for (final count in [15, 5, 0]) {
      testWidgets('moves to the last available page ($count rows)',
          (tester) async {
        await tester.pumpWidget(_table(_rows(30)));
        await tester.tap(find.descendant(
            of: find.byType(ToggleButtons), matching: find.text('3')));
        await tester.pumpAndSettle();
        expect(find.text('name20'), findsOneWidget);

        await tester.pumpWidget(_table(_rows(count)));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        if (count > 0) expect(find.text('name${count - 1}'), findsOneWidget);
      });
    }
  });

  group('parent rebuilds with equal inline headers and rows', () {
    for (final multiple in [true, false]) {
      testWidgets('keeps rows expanded (multipleExpansion: $multiple)',
          (tester) async {
        await tester.pumpWidget(_table(_rows(5), multipleExpansion: multiple));
        await tester.tap(find.byIcon(Icons.expand_more).first);
        await tester.pumpAndSettle();
        expect(find.text('extra0'), findsOneWidget);

        await tester.pumpWidget(_table(_rows(5), multipleExpansion: multiple));
        await tester.pumpAndSettle();

        expect(find.text('extra0'), findsOneWidget);
      });
    }

    testWidgets('keeps the sort icon, order and sort cycle', (tester) async {
      await tester.pumpWidget(_table(_rows(5)));
      await tester.tap(find.text('ID'));
      await tester.pumpAndSettle();

      await tester.pumpWidget(_table(_rows(5)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.arrow_drop_up), findsOneWidget);

      // The next tap continues to descending instead of restarting.
      await tester.tap(find.text('ID'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_table(_rows(5)));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
      expect(tester.getTopLeft(find.text('name4')).dy,
          lessThan(tester.getTopLeft(find.text('name0')).dy));
    });

    testWidgets('still picks up rows added to the same list', (tester) async {
      final rows = _rows(2);
      await tester.pumpWidget(_table(rows));

      rows.add(_rows(3).last);
      await tester.pumpWidget(_table(rows));
      await tester.pumpAndSettle();

      expect(find.text('name2'), findsOneWidget);
    });
  });

  testWidgets('rebuilding with the same instances keeps rows expanded',
      (tester) async {
    final headers = _headers();
    final rows = _rows(5);
    Widget build() => MaterialApp(
          home: Scaffold(
            body: ExpandableDataTable(
              headers: headers,
              rows: rows,
              visibleColumnCount: 2,
            ),
          ),
        );

    await tester.pumpWidget(build());
    await tester.tap(find.byIcon(Icons.expand_more).first);
    await tester.pumpAndSettle();

    await tester.pumpWidget(build());
    await tester.pumpAndSettle();

    expect(find.text('extra0'), findsOneWidget);
  });

  group('cells do not line up with the headers', () {
    testWidgets('values are placed under their own header', (tester) async {
      await tester.pumpWidget(_table([
        ExpandableRow(cells: [
          ExpandableCell<String>(columnTitle: 'Extra', value: 'extra'),
          ExpandableCell<String>(columnTitle: 'Name', value: 'name'),
          ExpandableCell<int>(columnTitle: 'ID', value: 42),
        ]),
      ]));

      expect(_left(tester, '42'), _left(tester, 'ID'));
      expect(_left(tester, 'name'), _left(tester, 'Name'));
      expect(find.text('extra'), findsNothing);
    });

    testWidgets('a missing cell does not shift the others', (tester) async {
      await tester.pumpWidget(_table([
        ..._rows(1),
        ExpandableRow(cells: [
          ExpandableCell<String>(columnTitle: 'Name', value: 'only'),
          ExpandableCell<String>(columnTitle: 'Extra', value: 'extra'),
        ]),
      ]));

      expect(_left(tester, 'only'), _left(tester, 'name0'));
    });
  });

  testWidgets('only sortable headers are announced as buttons', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExpandableDataTable(
          headers: [
            ExpandableColumn<String>(columnTitle: 'Sortable', columnFlex: 1),
            ExpandableColumn<String>(
                columnTitle: 'Fixed', columnFlex: 1, isSortable: false),
          ],
          rows: const [],
          visibleColumnCount: 2,
        ),
      ),
    ));

    expect(
        tester.getSemantics(find.text('Sortable')),
        matchesSemantics(
            label: 'Sortable', isButton: true, hasTapAction: true));
    expect(tester.getSemantics(find.text('Fixed')),
        matchesSemantics(label: 'Fixed'));
  });
}
