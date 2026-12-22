import 'package:dukannwalaa/common/widgets/utility.dart';

bool pinCodeValidator(String pinCode) {
  if (pinCode.length == 6) {
    return true;
  } else {
    showSnackBar('Please enter valid pin code');
    return false;
  }
}
