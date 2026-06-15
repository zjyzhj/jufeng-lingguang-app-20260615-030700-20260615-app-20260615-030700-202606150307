import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tool_room_handoff_log/main.dart';

void main() {
  testWidgets('shows all seven product routes without generic scaffold',
      (tester) async {
    await tester
        .pumpWidget(ToolHandoffApp(repository: MemoryHandoffRepository()));
    await tester.pumpAndSettle();

    expect(find.text('Tool Room Handoff Log'), findsOneWidget);
    for (final label in <String>[
      'Scan Tool',
      'Tool Detail Form',
      'Handoff Board',
      'Handoff Detail',
      'History Log',
      'Borrower Lookup',
      'Settings',
    ]) {
      expect(find.text(label), findsWidgets);
    }
    expect(
        find.text('You have pushed the button this many times:'), findsNothing);
  });

  testWidgets(
      'creates a handoff, reads back attachment count, and advances status flow',
      (tester) async {
    await tester
        .pumpWidget(ToolHandoffApp(repository: MemoryHandoffRepository()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('capture_tag_button')));
    await tester.tap(find.byKey(const Key('capture_tag_button')));
    await tester.pumpAndSettle();
    expect(find.text('Tool Detail Form'), findsWidgets);
    expect(find.textContaining('Scanner adapter captured'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('tool_name_field')));
    await tester.enterText(
        find.byKey(const Key('tool_name_field')), 'Calibrated press gauge');
    await tester.ensureVisible(find.byKey(const Key('borrower_name_field')));
    await tester.enterText(
        find.byKey(const Key('borrower_name_field')), 'Jordan Pike');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save_handoff_button')));
    await tester.tap(find.byKey(const Key('save_handoff_button')));
    await tester.pumpAndSettle();

    expect(find.text('Handoff Board'), findsWidgets);
    expect(find.text('Calibrated press gauge'), findsOneWidget);
    expect(find.text('Jordan Pike'), findsOneWidget);

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('captured'), findsOneWidget);
    expect(find.textContaining('1 persisted media ref'), findsWidgets);
    expect(find.byType(Image), findsWidgets);

    for (var i = 0; i < 4; i++) {
      await tester
          .ensureVisible(find.byKey(const Key('advance_status_button')));
      await tester.tap(find.byKey(const Key('advance_status_button')));
      await tester.pumpAndSettle();
    }
    expect(find.text('exported'), findsWidgets);
  });

  testWidgets('searches borrower and exposes export settings entry',
      (tester) async {
    final now = DateTime(2026, 6, 15, 8);
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'handoff-test',
          barcode: 'TAG-9001',
          toolName: 'Impact driver',
          borrowerName: 'Avery Stone',
          condition: 'fair',
          checkoutAt: now,
          expectedReturnAt: now.add(const Duration(hours: 8)),
          attachmentCount: 3,
          status: HandoffStatus.exportReady,
          history: const ['captured: seeded test record'],
        ),
      ],
    );

    await tester.pumpWidget(ToolHandoffApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Borrower Lookup'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('borrower_search_field')), 'Avery');
    await tester.pumpAndSettle();
    expect(find.text('Impact driver'), findsOneWidget);
    expect(find.text('1 current checkouts'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Export handoff log button'), findsOneWidget);
    await tester.tap(find.byKey(const Key('export_log_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Exported 1 ready handoff'), findsWidgets);
  });

  testWidgets(
      'exports borrower lookup results from settings into summary and history status readback',
      (tester) async {
    final now = DateTime(2026, 6, 15, 8);
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'export-ready-handoff',
          barcode: 'TAG-EXPORTED',
          toolName: 'Laser level kit',
          borrowerName: 'Avery Stone',
          condition: 'good',
          checkoutAt: now,
          expectedReturnAt: now.add(const Duration(hours: 8)),
          attachmentCount: 2,
          status: HandoffStatus.exportReady,
          history: const ['export_ready: verified by supervisor'],
        ),
      ],
    );

    await tester.pumpWidget(ToolHandoffApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Borrower Lookup'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('borrower_search_field')), 'Avery');
    await tester.pumpAndSettle();
    expect(find.text('Laser level kit'), findsOneWidget);
    expect(find.text('1 current checkouts'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('export_log_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Exported 1 ready handoff'), findsWidgets);

    final savedSettings = await repository.loadSettings();
    expect(savedSettings.lastExportSummary,
        'Exported 1 ready handoff(s) from Tool crib A');

    final savedHandoffs = await repository.loadHandoffs();
    expect(savedHandoffs.single.status, HandoffStatus.exported);
    expect(savedHandoffs.single.actualReturnAt, isNotNull);
    expect(savedHandoffs.single.history.last,
        startsWith('exported: included in 0.0.5 export summary at'));

    await tester.tap(find.text('History Log'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('history_row_export-ready-handoff')),
        findsOneWidget);
    expect(find.text('Laser level kit'), findsOneWidget);
    expect(find.textContaining('Avery Stone · exported · returned'),
        findsOneWidget);
  });

  testWidgets(
      '0.0.5 export summary shows included records, timestamp, and persisted history readback',
      (tester) async {
    final now = DateTime(2026, 6, 15, 8);
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'export-laser',
          barcode: 'TAG-LASER',
          toolName: 'Laser level kit',
          borrowerName: 'Avery Stone',
          condition: 'good',
          checkoutAt: now,
          expectedReturnAt: now.add(const Duration(hours: 8)),
          attachmentCount: 2,
          status: HandoffStatus.exportReady,
          history: const ['export_ready: verified by supervisor'],
        ),
        HandoffRecord(
          id: 'export-impact',
          barcode: 'TAG-IMPACT',
          toolName: 'Impact driver',
          borrowerName: 'Jordan Pike',
          condition: 'fair',
          checkoutAt: now,
          expectedReturnAt: now.add(const Duration(hours: 8)),
          attachmentCount: 1,
          status: HandoffStatus.exportReady,
          history: const ['export_ready: staged for export'],
        ),
        HandoffRecord(
          id: 'active-only',
          barcode: 'TAG-ACTIVE',
          toolName: 'Active torque wrench',
          borrowerName: 'Casey Active',
          condition: 'good',
          checkoutAt: now,
          expectedReturnAt: now.add(const Duration(hours: 8)),
          attachmentCount: 1,
          status: HandoffStatus.captured,
          history: const ['captured: not export ready'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: settingsPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('0.0.5 Export Summary'), findsOneWidget);
    expect(find.text('No records exported yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('export_log_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Exported 2 ready handoff'), findsWidgets);
    expect(find.text('0.0.5 Export Summary'), findsOneWidget);
    expect(
        find.text('Laser level kit · TAG-LASER | Impact driver · TAG-IMPACT'),
        findsOneWidget);
    expect(find.text('2 handoff(s) included'), findsOneWidget);
    expect(find.textContaining('Last export timestamp'), findsWidgets);
    expect(
      find.text(
          'Export action persisted to settings and each included handoff history.'),
      findsOneWidget,
    );

    final savedSettings = await repository.loadSettings();
    expect(savedSettings.lastExportSummary,
        'Exported 2 ready handoff(s) from Tool crib A');
    expect(savedSettings.lastExportRecordIds,
        const ['export-laser', 'export-impact']);
    expect(savedSettings.lastExportedAt, isNotNull);

    final savedHandoffs = await repository.loadHandoffs();
    expect(
      savedHandoffs
          .where((record) => record.id != 'active-only')
          .every((record) => record.status == HandoffStatus.exported),
      isTrue,
    );
    expect(
      savedHandoffs.where((record) => record.id != 'active-only').every(
          (record) => record.history.last
              .startsWith('exported: included in 0.0.5 export summary at')),
      isTrue,
    );
    expect(
      savedHandoffs.singleWhere((record) => record.id == 'active-only').status,
      HandoffStatus.captured,
    );
  });

  testWidgets(
      'history log shows only completed handoffs grouped by return day with search and refresh',
      (tester) async {
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'active-handoff',
          barcode: 'TAG-ACTIVE',
          toolName: 'Active torque wrench',
          borrowerName: 'Casey Active',
          condition: 'good',
          checkoutAt: DateTime(2026, 6, 14, 9),
          expectedReturnAt: DateTime(2026, 6, 15, 9),
          attachmentCount: 1,
          status: HandoffStatus.captured,
          history: const ['captured: not complete yet'],
        ),
        HandoffRecord(
          id: 'old-return',
          barcode: 'TAG-OLD',
          toolName: 'Loaner ladder',
          borrowerName: 'Riley Day',
          condition: 'fair',
          checkoutAt: DateTime(2026, 6, 13, 7),
          expectedReturnAt: DateTime(2026, 6, 13, 17),
          actualReturnAt: DateTime(2026, 6, 13, 16, 30),
          attachmentCount: 2,
          status: HandoffStatus.reviewed,
          history: const ['reviewed: borrower returned the tool'],
        ),
        HandoffRecord(
          id: 'new-return',
          barcode: 'TAG-NEW',
          toolName: 'Inspection camera',
          borrowerName: 'Avery Stone',
          condition: 'good',
          checkoutAt: DateTime(2026, 6, 14, 8),
          expectedReturnAt: DateTime(2026, 6, 14, 18),
          actualReturnAt: DateTime(2026, 6, 14, 19, 5),
          attachmentCount: 3,
          status: HandoffStatus.exported,
          history: const ['exported: completed handoff'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: historyLogPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('history_day_2026-06-14')), findsOneWidget);
    expect(find.byKey(const Key('history_day_2026-06-13')), findsOneWidget);
    expect(find.text('Inspection camera'), findsOneWidget);
    expect(find.text('Loaner ladder'), findsOneWidget);
    expect(find.text('Active torque wrench'), findsNothing);
    expect(
      find.textContaining(
          'Avery Stone · exported · returned 06/14 19:05 · 3 persisted media ref(s)'),
      findsOneWidget,
    );
    expect(find.byType(Image), findsWidgets);
    expect(find.byIcon(Icons.check_circle), findsWidgets);
    expect(find.byKey(const Key('history_refresh_button')), findsOneWidget);

    await tester.enterText(
        find.byKey(const Key('history_search_field')), 'Riley');
    await tester.pumpAndSettle();
    expect(find.text('Loaner ladder'), findsOneWidget);
    expect(find.text('Inspection camera'), findsNothing);
  });

  testWidgets(
      '0.0.2 review evidence shows preview replacement and submit review readback',
      (tester) async {
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'review-evidence-handoff',
          barcode: 'TAG-REVIEW',
          toolName: 'Thermal imager kit',
          borrowerName: 'Maya Chen',
          condition: 'good',
          checkoutAt: DateTime(2026, 6, 15, 9),
          expectedReturnAt: DateTime(2026, 6, 15, 17),
          attachmentCount: 2,
          status: HandoffStatus.captured,
          history: const ['captured: seeded review evidence record'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: handoffBoardPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('0.0.2 Review Evidence'), findsOneWidget);
    expect(
        find.text('full preview · replacement reflected · review queue sync'),
        findsOneWidget);
    expect(find.text('ready for submit_review'), findsOneWidget);

    await tester.ensureVisible(find.text('Edit button'));
    await tester.tap(find.text('Edit button'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('replace_media_button')));
    await tester.tap(find.byKey(const Key('replace_media_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Replaced deterministic media preview'),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('save_handoff_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('advance_status_button')));
    await tester.tap(find.byKey(const Key('advance_status_button')));
    await tester.pumpAndSettle();

    expect(find.text('submitted as in_review'), findsOneWidget);
    final saved = await repository.loadHandoffs();
    expect(saved.single.status, HandoffStatus.inReview);
    expect(saved.single.mediaRefs, isNotEmpty);
  });

  testWidgets(
      '0.0.3 resolve revision flags needs-revision reason and marks reviewed with history readback',
      (tester) async {
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'revision-handoff',
          barcode: 'TAG-REVISION',
          toolName: 'Borescope camera',
          borrowerName: 'Jordan Pike',
          condition: 'fair',
          checkoutAt: DateTime(2026, 6, 15, 9),
          expectedReturnAt: DateTime(2026, 6, 15, 17),
          attachmentCount: 2,
          status: HandoffStatus.inReview,
          history: const ['in_review: awaiting supervisor decision'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: handoffBoardPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('0.0.3 Revision state'), findsOneWidget);
    expect(find.text('in_review'), findsWidgets);

    await tester.ensureVisible(find.byKey(const Key('flag_revision_button')));
    await tester.tap(find.byKey(const Key('flag_revision_button')));
    await tester.pumpAndSettle();

    expect(find.text('needs-revision state visible'), findsOneWidget);
    expect(
      find.text('Needs revision: confirm return condition and media proof'),
      findsWidgets,
    );
    var saved = await repository.loadHandoffs();
    expect(saved.single.status, HandoffStatus.needsRevision);
    expect(saved.single.revisionReason,
        'Needs revision: confirm return condition and media proof');
    expect(saved.single.history.last,
        'needs_revision: Needs revision: confirm return condition and media proof');

    await tester.ensureVisible(find.byKey(const Key('mark_reviewed_button')));
    await tester.tap(find.byKey(const Key('mark_reviewed_button')));
    await tester.pumpAndSettle();

    expect(find.text('reviewed after revision'), findsWidgets);
    saved = await repository.loadHandoffs();
    expect(saved.single.status, HandoffStatus.reviewed);
    expect(saved.single.actualReturnAt, isNotNull);
    expect(saved.single.history.last,
        'mark_reviewed: revision resolved and read back in history');

    await tester.tap(find.text('History Log'));
    await tester.pumpAndSettle();
    expect(
        find.byKey(const Key('history_row_revision-handoff')), findsOneWidget);
    expect(find.text('Borescope camera'), findsOneWidget);
    expect(find.textContaining('Jordan Pike · reviewed · returned'),
        findsOneWidget);
    expect(
      find.textContaining(
          'Needs revision: confirm return condition and media proof'),
      findsWidgets,
    );
  });

  testWidgets(
      'removes media from a board record through the detail form and persists readback',
      (tester) async {
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'media-edit-handoff',
          barcode: 'TAG-MEDIA',
          toolName: 'Fiber scope camera',
          borrowerName: 'Maya Chen',
          condition: 'good',
          checkoutAt: DateTime(2026, 6, 15, 9),
          expectedReturnAt: DateTime(2026, 6, 15, 17),
          attachmentCount: 3,
          status: HandoffStatus.captured,
          history: const ['captured: seeded media record'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: handoffBoardPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fiber scope camera'), findsOneWidget);
    expect(find.text('3 media'), findsOneWidget);

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 persisted media ref'), findsWidgets);
    expect(find.byType(Image), findsWidgets);

    await tester.ensureVisible(find.text('Edit button'));
    await tester.tap(find.text('Edit button'));
    await tester.pumpAndSettle();
    expect(find.text('Tool Detail Form'), findsWidgets);
    expect(find.textContaining('3 persisted media ref'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('remove_media_button')));
    await tester.tap(find.byKey(const Key('remove_media_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('remove_media_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 persisted media ref'), findsOneWidget);
    expect(find.textContaining('Removed persisted media preview · 1 attached'),
        findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('save_handoff_button')));
    await tester.tap(find.byKey(const Key('save_handoff_button')));
    await tester.pumpAndSettle();

    expect(find.text('Handoff Board'), findsWidgets);
    expect(find.text('1 media'), findsOneWidget);

    final saved = await repository.loadHandoffs();
    expect(saved, hasLength(1));
    expect(saved.single.attachmentCount, 1);
    expect(saved.single.mediaRefs, hasLength(1));
    expect(saved.single.history.last,
        'updated: saved with 1 persisted media ref(s)');
  });

  testWidgets(
      '0.0.4 delete_photo hides evidence and restore_evidence returns detail readback',
      (tester) async {
    const removedRef = 'deterministic-media-amber-saw';
    const retainedRef = 'deterministic-media-blue-gauge';
    final repository = MemoryHandoffRepository(
      initialHandoffs: [
        HandoffRecord(
          id: 'restore-media-handoff',
          barcode: 'TAG-RESTORE',
          toolName: 'Thermal scanner',
          borrowerName: 'Maya Chen',
          condition: 'good',
          checkoutAt: DateTime(2026, 6, 15, 9),
          expectedReturnAt: DateTime(2026, 6, 15, 17),
          mediaRefs: const [removedRef, retainedRef],
          status: HandoffStatus.captured,
          history: const ['captured: seeded restore media record'],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: repository,
          initialPageId: handoffBoardPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('0.0.4 Remove/Restore Media'), findsOneWidget);
    expect(find.byKey(const Key('media_preview_$removedRef')), findsOneWidget);
    expect(find.byKey(const Key('media_preview_$retainedRef')), findsOneWidget);
    expect(find.text('no removed evidence pending'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('delete_photo_button')));
    await tester.tap(find.byKey(const Key('delete_photo_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('media_preview_$removedRef')), findsNothing);
    expect(find.byKey(const Key('media_preview_$retainedRef')), findsOneWidget);
    expect(
      find.text('1 removed · restore available: $removedRef'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Removed evidence $removedRef · undo/restore'),
      findsWidgets,
    );
    var saved = await repository.loadHandoffs();
    expect(saved.single.mediaRefs, const [retainedRef]);
    expect(saved.single.removedMediaRefs, const [removedRef]);
    expect(saved.single.history.last,
        'delete_photo: removed $removedRef from visible evidence');

    await tester
        .ensureVisible(find.byKey(const Key('restore_evidence_button')));
    await tester.tap(find.byKey(const Key('restore_evidence_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('media_preview_$removedRef')), findsOneWidget);
    expect(find.byKey(const Key('media_preview_$retainedRef')), findsOneWidget);
    expect(find.text('no removed evidence pending'), findsOneWidget);
    expect(
      find.textContaining('Restored evidence $removedRef · visible'),
      findsWidgets,
    );
    saved = await repository.loadHandoffs();
    expect(saved.single.mediaRefs, const [removedRef, retainedRef]);
    expect(saved.single.removedMediaRefs, isEmpty);
    expect(saved.single.history.last,
        'restore_evidence: restored $removedRef into item detail');
  });

  testWidgets(
      '1.1.0 release readiness readback summarizes MVP flows and keeps main chain accessible',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HandoffHomePage(
          repository: MemoryHandoffRepository(),
          initialPageId: settingsPageId,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('release_readiness_card')), findsOneWidget);
    expect(find.text('1.1.0 MVP Acceptance'), findsOneWidget);
    expect(find.text('1.1.0+11'), findsWidgets);
    expect(find.text('PASS · 0 P0 blockers'), findsOneWidget);
    expect(
      find.text(
          'capture item → review evidence → resolve revision → media remove/restore → export summary'),
      findsOneWidget,
    );
    expect(
      find.text(
          'scan_tool, tool_detail_form, handoff_board, handoff_detail, history_log, borrower_lookup, settings'),
      findsOneWidget,
    );
    expect(
        find.byKey(const Key('release_readiness_explanation')), findsOneWidget);
    expect(find.byKey(const Key('iap_balance_card')), findsOneWidget);
    expect(find.text('1.1.0 Evidence Credit Balance'), findsOneWidget);
    expect(find.text('100 evidence credits available'), findsWidgets);
    expect(find.byKey(const Key('protocol_links_card')), findsOneWidget);
    expect(
        find.text('https://developer.apple.com/support/terms/'), findsWidgets);
    expect(
        find.byKey(const Key('release_1_1_integration_card')), findsOneWidget);
    expect(find.byKey(const Key('release_1_1_integration_explanation')),
        findsOneWidget);
    expect(
      find.textContaining('spend point: Add media'),
      findsOneWidget,
    );

    await tester.tap(find.text('Scan Tool'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('capture_tag_button')), findsOneWidget);

    await tester.tap(find.text('Tool Detail Form'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('save_handoff_button')), findsOneWidget);

    await tester.tap(find.text('Handoff Board'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('board_search_field')), findsOneWidget);
  });
}
