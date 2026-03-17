// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

/// Serviço de integração com Firebase (para implementação futura)
/// 
/// Este serviço será usado para:
/// - Autenticação de usuários
/// - Backup de dados na nuvem
/// - Sincronização entre dispositivos
class FirebaseService {
  // static final FirebaseAuth _auth = FirebaseAuth.instance;
  // static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Inicializa o Firebase
  static Future<void> initialize() async {
    // TODO: Implementar quando configurar Firebase
    // await Firebase.initializeApp();
  }

  /// Login anônimo
  static Future<void> signInAnonymously() async {
    // TODO: Implementar
    // await _auth.signInAnonymously();
  }

  /// Verifica se está logado
  static bool isSignedIn() {
    // return _auth.currentUser != null;
    return false;
  }

  /// Backup de dados para a nuvem
  static Future<void> backupData(Map<String, dynamic> data) async {
    // TODO: Implementar
    // final user = _auth.currentUser;
    // if (user != null) {
    //   await _firestore.collection('users').doc(user.uid).set(data);
    // }
  }

  /// Restaura dados da nuvem
  static Future<Map<String, dynamic>?> restoreData() async {
    // TODO: Implementar
    // final user = _auth.currentUser;
    // if (user != null) {
    //   final doc = await _firestore.collection('users').doc(user.uid).get();
    //   return doc.data();
    // }
    return null;
  }

  /// Logout
  static Future<void> signOut() async {
    // TODO: Implementar
    // await _auth.signOut();
  }
}
