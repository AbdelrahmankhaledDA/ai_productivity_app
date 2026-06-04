import 'package:aiproductivityapp/app.dart';
import 'package:aiproductivityapp/features/auth/domain/entities/user_entity.dart';
import 'package:aiproductivityapp/features/auth/domain/repositories/auth_repository.dart';
import 'package:aiproductivityapp/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App shows splash title', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWith((ref) => _FakeAuthRepository()),
        ],
        child: const AiProductivityApp(),
      ),
    );
    await tester.pump();
    expect(find.text('AI Productivity'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1800));
  });
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Future<UserEntity?> getCurrentUser() async => null;

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<UserEntity> signInWithGoogle() {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}
