import 'package:mynotes/core/utils/app_constants.dart';

class AppValidators {
  static String? validateNotEmpty(String? value) {
    if (value == null || value.isEmpty) {
      return 'Field is empty. Please fill it.';
    }
    return null;
  }

  static String? validateNoteLength(String? value) {
    if (value != null && value.length > AppConstants.maxNoteLength) {
      return 'Note exceeds maximum length of ${AppConstants.maxNoteLength} characters.';
    }
    return null;
  }
}
