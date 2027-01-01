import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/auth/models/auth_user.dart';

void main() {
  test('AuthUser parses the backend /auth/me shape', () {
    final user = AuthUser.fromJson({
      'id': 'user-1',
      'name': 'Admin User',
      'email': 'admin@example.com',
      'role': 'ADMIN',
    });

    expect(user.id, 'user-1');
    expect(user.name, 'Admin User');
    expect(user.email, 'admin@example.com');
    expect(user.role, 'ADMIN');
    expect(user.isAdmin, isTrue);
  });
}
