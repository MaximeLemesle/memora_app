import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:memora_app/core/services/analytics.service.dart';
import 'package:memora_app/features/user/data/data-sources/user.data_source.dart';
import 'package:memora_app/features/user/data/repositories/user.repository_impl.dart';
import 'package:memora_app/features/user/domain/entities/user.entity.dart';
import 'package:memora_app/features/user/domain/repository/user.repository.dart';

class AuthService {
  final FirebaseAuth _auth;
  final UserRepository userRepository;

  AuthService({
    FirebaseAuth? auth,
    UserRepository? userRepository,
  })  : _auth = auth ?? FirebaseAuth.instance,
        userRepository = userRepository ??
            UserRepositoryImpl(
              dataSource: UserDataSource(firestore: FirebaseFirestore.instance),
            );

  /// Starts a session without an account, so a first book can be made
  /// before any form. Reuses the current session if there is one.
  Future<bool> signInAnonymously() async {
    try {
      if (_auth.currentUser != null) return true;
      final credential = await _auth.signInAnonymously();
      final user = credential.user;
      if (user != null) {
        await userRepository
            .createUser(UserEntity(uid: user.uid, name: '', email: ''));
      }
      return true;
    } on FirebaseAuthException catch (e) {
      Fluttertoast.showToast(
        msg: 'Connexion impossible : ${e.message}',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.SNACKBAR,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0,
      );
      return false;
    }
  }

  /// Sign Up a new user. An anonymous user keeps their uid, albums and
  /// orders: the email credential is linked to the current account.
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final current = _auth.currentUser;
      final wasAnonymous = current != null && current.isAnonymous;
      final UserCredential userCredential = current != null &&
              current.isAnonymous
          ? await current.linkWithCredential(
              EmailAuthProvider.credential(email: email, password: password),
            )
          : await _auth.createUserWithEmailAndPassword(
              email: email,
              password: password,
            );

      User? user = userCredential.user;
      if (user != null) {
        await userRepository.createUser(
          UserEntity(uid: user.uid, name: name, email: user.email!),
        );
      }

      if (wasAnonymous) await Analytics.accountSaved();

      await Future.delayed(const Duration(seconds: 1));

      return true;
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'weak-password') {
        message = 'Le mot de passe est trop faible.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Un compte existe déjà avec cet email.';
      } else if (e.code == 'invalid-email') {
        message = 'Adresse mail invalide.';
      } else {
        message = 'Erreur inconnue: ${e.message}';
      }
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.SNACKBAR,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0,
      );
      return false;
    }
  }

  /// Sign In an existing user
  Future<void> signin({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await Future.delayed(const Duration(seconds: 1));
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, '/home_page');
    } on FirebaseAuthException catch (e) {
      String message = '';
      if (e.code == 'invalid-credential') {
        message = 'Adresse mail ou mot de passe incorrect.';
      } else {
        message = 'Erreur inconnue: ${e.message}';
      }
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.SNACKBAR,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 14.0,
      );
    } catch (e) {
      debugPrint("Error in signin: $e");
    }
  }

  /// Sign Out the current user
  Future<void> signout({required BuildContext context}) async {
    await FirebaseAuth.instance.signOut();
    await Future.delayed(Duration(seconds: 1));
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, '/landing_page');
  }
}
