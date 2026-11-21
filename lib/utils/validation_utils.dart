/// Returns `true` if [str] is not `null` and contains at least one
/// non-whitespace character.
///
/// Leading and trailing whitespace is ignored via [String.trim].
bool isValidString(String? str) {
  if (str == null || str.trim().isEmpty) {
    return false;
  }

  return true;
}

/// Validates that [str] is a non-empty string.
///
/// Returns `null` when the value is valid, or an error message
/// ("This field cannot be empty") when it is not.
/// Suitable for use with [Form] and [TextFormField] validators.
String? isValidStringValidator(String? str) {
  if (!isValidString(str)) {
    return "This field cannot be empty";
  }

  return null;
}

/// Returns `true` if [email] is a valid email address.
///
/// A valid email address is a non-empty string that matches the standard
/// email format (e.g. `user@agromate.com`).
bool isValidEmail(String? email) {
  if (email == null || email.trim().isEmpty) {
    return false;
  }

  final regex = RegExp(
    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$',
  );

  return regex.hasMatch(email);
}

/// Validates that [email] is a non-empty, well-formed email address.
///
/// Returns `null` when the value is valid, or an error message otherwise:
/// - `"Email cannot be empty"` when the field is blank.
/// - `"Please enter a valid email"` when the format is invalid.
///
/// Suitable for use with [Form] and [TextFormField] validators.
String? isValidEmailValidator(String? email) {
  if (!isValidString(email)) {
    return "Email cannot be empty";
  }

  if (!isValidEmail(email)) {
    return "Please enter a valid email";
  }

  return null;
}

/// Returns `true` if [password] meets the minimum security requirements.
///
/// A valid password must satisfy **all** of the following conditions:
/// - Not `null` and contains at least one non-whitespace character.
/// - At least **8 characters** in length.
/// - Contains **at least one digit** (`0-9`).
/// - Contains **at least one special character** from the set
///   `! @ # $ & * ~`.
bool isValidPassword(String? password) {
  if (password == null || password.trim().isEmpty) {
    return false;
  }

  if (password.length < 8) {
    return false;
  }

  final regex = RegExp(r'^(?=.*[0-9])(?=.*[!@#\$&*~]).+$');
  return regex.hasMatch(password);
}

/// Validates that [password] meets the minimum security requirements.
///
/// Returns `null` when the value is valid, or an error message otherwise:
/// - `"Password cannot be empty"` when the field is blank.
/// - `"Password must be at least 8 characters long"` when too short.
/// - `"Password must contain at least one number and one special character"`
///   when the required character classes are missing.
///
/// Suitable for use with [Form] and [TextFormField] validators.
String? isValidPasswordValidator(String? password) {
  if (!isValidString(password)) {
    return "Password cannot be empty";
  }

  if (password!.length < 8) {
    return "Password must be at least 8 characters long";
  }

  final regex = RegExp(r'^(?=.*[0-9])(?=.*[!@#\$&*~]).+$');
  if (!regex.hasMatch(password)) {
    return "Password must contain at least one number and one special character";
  }

  return null;
}
