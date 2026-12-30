import 'dart:io';

import 'package:amansi_network/testing.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/restaurant/data/api_business_profile_repository.dart';
import 'package:vendor_app/features/restaurant/data/business_details.dart';
import 'package:vendor_app/features/restaurant/data/business_image.dart';

void main() {
  late RecordingHttpAdapter server;

  setUp(() => server = RecordingHttpAdapter());

  group('the profile', () {
    late ApiBusinessProfileRepository profiles;

    setUp(() {
      profiles = ApiBusinessProfileRepository(server.client);
      server.nextResponse = {
        'legalName': 'Awa SARL',
        'displayName': 'Chez Awa',
        'description': null,
        'businessPhoneNumber': '+22370000001',
        'businessEmail': 'awa@example.com',
        'logoUrl': 'https://photos.example/logo.jpg',
        'coverImageUrl': null,
      };
    });

    test('is read and its details are sent back', () async {
      final profile = await profiles.fetch();
      expect(
        (profile.legalName, profile.logoUrl, profile.coverUrl),
        ('Awa SARL', 'https://photos.example/logo.jpg', null),
      );
      await profiles.update(
        const BusinessDetails(displayName: 'Awa', description: 'Riz', phoneNumber: '+22370000009', email: 'a@b.ml'),
      );

      expect((server.method, server.path), ('PUT', '/api/v1/vendor/business'));
      expect(server.body, {
        'displayName': 'Awa',
        'description': 'Riz',
        'businessPhoneNumber': '+22370000009',
        'businessEmail': 'a@b.ml',
      });
    });

    test('each photo goes to its own address under its own name', () async {
      final folder = Directory.systemTemp.createTempSync('profile');
      addTearDown(() => folder.deleteSync(recursive: true));
      final photo = File('${folder.path}/photo.jpg')..writeAsBytesSync([1]);
      await profiles.replaceImage(BusinessImage.logo, photo.path);
      await profiles.replaceImage(BusinessImage.cover, photo.path);
      await profiles.removeCover();

      expect(server.requests.map((request) => '${request.method} ${request.path}'), [
        'POST /api/v1/vendor/business/logo',
        'POST /api/v1/vendor/business/cover-image',
        'DELETE /api/v1/vendor/business/cover-image',
      ]);
      expect(server.requests.take(2).map((request) => (request.body! as FormData).files.single.key), [
        'logo',
        'coverImage',
      ]);
    });
  });
}
