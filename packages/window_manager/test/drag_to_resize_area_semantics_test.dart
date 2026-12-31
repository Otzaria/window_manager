import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:window_manager/window_manager.dart';

void main() {
  testWidgets('resize edges are not accessibility nodes', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: DragToResizeArea(child: Center(child: Text('content'))),
      ),
    );
    final unnamed = <SemanticsNode>[];
    void visit(SemanticsNode node) {
      final data = node.getSemanticsData();
      const scrolls = [
        SemanticsAction.scrollUp,
        SemanticsAction.scrollDown,
        SemanticsAction.scrollLeft,
        SemanticsAction.scrollRight,
      ];
      if (data.label.isEmpty && scrolls.any(data.hasAction)) unnamed.add(node);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
    expect(unnamed, isEmpty);
    expect(find.text('content'), findsOneWidget);
    semantics.dispose();
  });
}
