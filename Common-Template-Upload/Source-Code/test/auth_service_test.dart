import 'package:flutter_test/flutter_test.dart';
import 'package:strengthspotter/models/user_account.dart';
import 'package:strengthspotter/services/auth_service.dart';

void main() {
  group('AuthService', () {
    test('validates name, email and password', () {
      expect(AuthService.validateName('A'), isNotNull);
      expect(AuthService.validateName('Ada'), isNull);
      expect(AuthService.validateEmail('not-an-email'), isNotNull);
      expect(AuthService.validateEmail('ada@example.com'), isNull);
      expect(AuthService.validatePassword('12345'), isNotNull);
      expect(AuthService.validatePassword('secret123'), isNull);
    });

    test('registers unique accounts and authenticates hashes', () {
      final UserAccount account = UserAccount.create(
        name: 'Ada Lovelace',
        email: 'Ada@Example.com',
        password: 'strongpass',
      );
      expect(account.email, 'ada@example.com');
      expect(account.verifyPassword('strongpass'), isTrue);
      expect(account.verifyPassword('wrongpass'), isFalse);

      expect(
        AuthService.register(
          name: 'Ada Lovelace',
          email: 'ada@example.com',
          password: 'strongpass',
          existingAccounts: <UserAccount>[account],
        ),
        isNotNull,
      );
      expect(
        AuthService.authenticate(
          email: 'Ada@example.com',
          password: 'strongpass',
          accounts: <UserAccount>[account],
        )?.id,
        account.id,
      );
      expect(
        AuthService.authenticate(
          email: 'ada@example.com',
          password: 'bad',
          accounts: <UserAccount>[account],
        ),
        isNull,
      );
    });
  });
}
