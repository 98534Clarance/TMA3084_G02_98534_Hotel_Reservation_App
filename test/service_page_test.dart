import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/models/service_item.dart';
import 'package:hotel_reservation_app/screens/service_page.dart';
import 'package:hotel_reservation_app/services/service_repository.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_service_repository.dart';

Future<void> pumpServicePage(
  WidgetTester tester,
  FakeServiceRepository repository,
) async {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(repository.close);
  await tester.pumpWidget(
    MaterialApp(
      home: ServicePage(userId: 'user-123', repository: repository),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('reads and displays the empty services state', (tester) async {
    final repository = FakeServiceRepository();
    await pumpServicePage(tester, repository);

    expect(repository.lastUserId, 'user-123');
    expect(find.text('No services yet. Tap + to add one.'), findsOneWidget);
  });

  testWidgets('validates a new service and creates it with its icon', (
    tester,
  ) async {
    final repository = FakeServiceRepository();
    await pumpServicePage(tester, repository);

    await tester.tap(find.text('Add service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a title.'), findsOneWidget);
    expect(find.text('Enter a description.'), findsOneWidget);
    expect(repository.created, isEmpty);

    await tester.enterText(find.byType(TextFormField).at(0), 'Laundry');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Self-service laundry room',
    );
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Printing').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.created, hasLength(1));
    expect(repository.created.single.title, 'Laundry');
    expect(repository.created.single.description, 'Self-service laundry room');
    expect(repository.created.single.iconName, 'Printing');
    expect(find.text('Service added.'), findsOneWidget);
    expect(find.text('Laundry'), findsOneWidget);
  });

  testWidgets('edits and deletes an existing service', (tester) async {
    const initialService = ServiceItem(
      id: 'service-1',
      title: 'Laundry',
      description: 'Old description',
      iconName: 'Laundry',
    );
    final repository = FakeServiceRepository(initial: [initialService]);
    await pumpServicePage(tester, repository);

    expect(find.text('Laundry'), findsOneWidget);
    await tester.tap(find.byTooltip('Edit service'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Laundry room');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Updated description',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.updated, hasLength(1));
    expect(repository.updated.single.id, 'service-1');
    expect(repository.updated.single.title, 'Laundry room');
    expect(find.text('Service updated.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete service'));
    await tester.pumpAndSettle();
    expect(
      find.text('Delete "Laundry room"? This cannot be undone.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(repository.deleted, ['service-1']);
    expect(find.text('Service deleted.'), findsOneWidget);
    expect(find.text('No services yet. Tap + to add one.'), findsOneWidget);
  });

  testWidgets('cancelling the add and delete dialogs leaves data unchanged', (
    tester,
  ) async {
    const initialService = ServiceItem(
      id: 'service-1',
      title: 'Study room',
      description: 'Quiet room',
      iconName: 'Study',
    );
    final repository = FakeServiceRepository(initial: [initialService]);
    await pumpServicePage(tester, repository);

    await tester.tap(find.text('Add service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.created, isEmpty);

    await tester.tap(find.byTooltip('Delete service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.deleted, isEmpty);
    expect(find.text('Study room'), findsOneWidget);
  });

  testWidgets('displays stream errors and reports Firebase write failures', (
    tester,
  ) async {
    final repository = _FailingWatchRepository(
      FirebaseException(plugin: 'firebase_database', message: 'Read denied'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: ServicePage(userId: 'user-123', repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not load services:'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await pumpServicePage(
      tester,
      FakeServiceRepository()
        ..createError = FirebaseException(
          plugin: 'firebase_database',
          message: 'Write denied',
        ),
    );
    await tester.tap(find.text('Add service'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Laundry');
    await tester.enterText(find.byType(TextFormField).at(1), 'Description');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save service: Write denied'), findsOneWidget);
  });
}

class _FailingWatchRepository implements ServiceRepository {
  _FailingWatchRepository(this.error);

  final FirebaseException error;

  @override
  Stream<List<ServiceItem>> watchServices(String uid) => Stream.error(error);

  @override
  Future<void> createService(String uid, ServiceItem service) async {}

  @override
  Future<void> updateService(String uid, ServiceItem service) async {}

  @override
  Future<void> deleteService(String uid, String serviceId) async {}
}
