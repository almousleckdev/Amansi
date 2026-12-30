import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/menu/data/dish_photo.dart';
import 'package:vendor_app/features/menu/presentation/dish_draft.dart';
import 'package:vendor_app/features/menu/presentation/dish_saver.dart';

import '../../support/fake_menu_repository.dart';
import '../../support/test_menu.dart';

void main() {
  late FakeMenuRepository menu;

  setUp(() => menu = FakeMenuRepository());

  test('a retry after a failed photo neither adds the dish twice nor sends a photo twice', () async {
    final draft = DishDraft();
    addTearDown(draft.dispose);
    draft.name.text = ' Tiep ';
    draft.price.text = '2000';
    draft
      ..chooseCategory('meals')
      ..toggleSection('plats')
      ..addPhotos(['/one.jpg']);
    menu.failures['join'] = const ApiException(kind: ApiErrorKind.network);

    await expectLater(DishSaver(menu).save(draft), throwsA(isA<ApiException>()));
    expect(draft.hasChanges, isTrue);
    menu.failures.clear();
    await DishSaver(menu).save(draft);

    expect(menu.changes, ['create Tiep', 'addPhoto tiep', 'update tiep', 'join plats']);
    expect(menu.savedDetails.first.price, cfa(2000));
    expect(menu.savedDetails.first.description, isNull);
    expect(draft.hasChanges, isFalse);
    expect(draft.photos, hasLength(1));
  });

  test('removed photos and sections are taken away', () async {
    const photo = DishPhoto(id: 'old', url: 'https://photos.example/old.jpg');
    final draft = DishDraft(
      dish: testDish('Yassa', photos: const [photo]),
      sectionIds: {'plats'},
    );
    addTearDown(draft.dispose);
    expect(draft.hasChanges, isFalse);
    draft
      ..removePhoto(photo)
      ..toggleSection('plats');
    await DishSaver(menu).save(draft);

    expect(menu.changes, ['update yassa', 'removePhoto old', 'leave plats']);
    expect(draft.hasChanges, isFalse);
  });

  test('six photos at most', () {
    final draft = DishDraft();
    addTearDown(draft.dispose);
    for (var index = 0; index < 8; index++) {
      draft.addPhotos(['/$index.jpg']);
    }
    expect(draft.photoCount, 6);
    expect(draft.canAddPhoto, isFalse);
  });
}
