import 'package:bloc_test/bloc_test.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tbc_screening_app/presentation/cubit/login/login_cubit.dart';
import 'package:tbc_screening_app/presentation/cubit/login/login_state.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

void main() {
  late MockFirebaseAuth mockAuth;

  setUp(() {
    mockAuth = MockFirebaseAuth();
  });

  group('LoginCubit', () {
    blocTest<LoginCubit, LoginState>(
      'signIn emits [LoginLoading, LoginSuccess] on valid credentials',
      setUp: () {
        when(() => mockAuth.signInWithEmailAndPassword(
              email: 'user@example.com',
              password: 'password123',
            )).thenAnswer((_) async => MockUserCredential());
      },
      build: () => LoginCubit(mockAuth),
      act: (cubit) => cubit.signIn('user@example.com', 'password123'),
      expect: () => [
        LoginLoading(),
        const LoginSuccess(message: 'Login successful!'),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'signIn emits [LoginLoading, LoginError] on wrong-password',
      setUp: () {
        when(() => mockAuth.signInWithEmailAndPassword(
              email: 'user@example.com',
              password: 'wrong',
            )).thenThrow(FirebaseAuthException(code: 'wrong-password'));
      },
      build: () => LoginCubit(mockAuth),
      act: (cubit) => cubit.signIn('user@example.com', 'wrong'),
      expect: () => [
        LoginLoading(),
        const LoginError('Wrong password provided for that user.'),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'signOut emits [LoginSignedOut] and never LoginSuccess',
      setUp: () {
        when(() => mockAuth.signOut()).thenAnswer((_) async {});
      },
      build: () => LoginCubit(mockAuth),
      act: (cubit) => cubit.signOut(),
      expect: () => [const LoginSignedOut()],
    );
  });
}
