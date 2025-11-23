import 'package:flutter_test/flutter_test.dart';
import 'package:genderchat/models/user.dart';

void main() {
  group('User Model', () {
    test('User.fromJson creates valid user', () {
      final json = {
        '_id': '123',
        'name': 'John Doe',
        'email': 'john@example.com',
        'gender': 'male',
      };

      final user = User.fromJson(json);

      expect(user.id, '123');
      expect(user.name, 'John Doe');
      expect(user.email, 'john@example.com');
      expect(user.gender, 'male');
    });

    test('User.toJson creates valid json', () {
      final user = User(
        id: '123',
        name: 'John Doe',
        email: 'john@example.com',
        gender: 'male',
      );

      final json = user.toJson();

      expect(json['id'], '123');
      expect(json['name'], 'John Doe');
      expect(json['email'], 'john@example.com');
      expect(json['gender'], 'male');
    });
  });
}