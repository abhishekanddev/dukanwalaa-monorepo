import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:dukannwalaa/env/env.dart';
import 'package:dukannwalaa/model/customer.dart';
import 'package:dukannwalaa/utility/string_constant.dart';
import 'package:dukannwalaa/utility/utility.dart';

class FireStoreDB {
  static String userCollectionRef = Env.userCollectionRef;
  static String deleteAccountCollectionRef = Env.deleteAccountCollectionRef;
  final _firebase = FirebaseFirestore.instance;
  late final CollectionReference _userRef;
  late final CollectionReference _deleteAccountRef;

  FireStoreDB() {
    _userRef = _firebase.collection(userCollectionRef).withConverter<Customer>(
        fromFirestore: (snapshots, _) => Customer.fromJson(snapshots.data()!),
        toFirestore: (user, _) => user.toJson());

    _deleteAccountRef = _firebase
        .collection(deleteAccountCollectionRef)
        .withConverter<Customer>(
            fromFirestore: (snapshots, _) =>
                Customer.fromJson(snapshots.data()!),
            toFirestore: (user, _) => user.toJson());
  }


  Future<Customer?> getUserByUserId(String docId) async {
    try {
      final QuerySnapshot querySnapshot = await _userRef
          .where(FieldPath.documentId, isEqualTo: docId)
          .limit(1) // Limit to one result since document IDs are unique
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.data() as Customer;
      } else {
        showSnackBar(
            'Something went wrong with this account please contact to customer support');
        return null; // User with the given docId doesn't exist
      }
    } catch (e) {
      return null;
    }
  }


  Future<String> checkIfPhoneNumberExists(String phoneNumber) async {
    try {
      final QuerySnapshot querySnapshot =
          await _userRef.where('mobile', isEqualTo: phoneNumber).get();
      return querySnapshot.docs[0].id;
    } catch (e) {
      kPrint('Error checking phone number: $e');
      return ''; // Assume phone number doesn't exist in case of error
    }
  }

  Future<Customer?> getCustomerByMobile(String phoneNumber) async {
    try {
      final QuerySnapshot querySnapshot =
      await _userRef.where('mobile', isEqualTo: phoneNumber).get();
      return querySnapshot.docs.first.data() as Customer;
    } catch (e) {
      kPrint('Error checking phone number: $e');
      return null; // Assume phone number doesn't exist in case of error
    }
  }

  Future<bool> deleteAccountRequest(Customer customer) async {
    try {

        var userId = await checkIfPhoneNumberExists(customer.mobile ?? '');
        if (userId.isEmpty) {
          return false;
        } else {
          final QuerySnapshot querySnapshot = await _deleteAccountRef
              .where('mobile', isEqualTo: customer.mobile ?? '')
              .get();
          if (querySnapshot.docs.isEmpty) {
            customer.updatedAt = DateTime.now().millisecondsSinceEpoch;
            customer.status = StringConstant.userDeactivate;
            final DocumentReference docRef = await _userRef.add(customer);
            customer.copyWith(id: docRef.id);
            await _userRef.doc(docRef.id).update(customer.toJson());
            await _deleteAccountRef.add(customer);
          }
          return true;
        }
    } catch (e) {
      rethrow;
    }
  }
}
