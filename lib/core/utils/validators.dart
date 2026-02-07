class Validators {
  Validators._();

  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? displayName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Display name is required';
    }
    if (value.length < 2) {
      return 'Display name must be at least 2 characters';
    }
    if (value.length > 30) {
      return 'Display name must be less than 30 characters';
    }
    return null;
  }

  static String? lobbyCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lobby code is required';
    }
    if (value.length != 6) {
      return 'Lobby code must be 6 characters';
    }
    final codeRegex = RegExp(r'^[A-Z0-9]+$');
    if (!codeRegex.hasMatch(value.toUpperCase())) {
      return 'Lobby code can only contain letters and numbers';
    }
    return null;
  }

  static String? lobbyName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Lobby name is required';
    }
    if (value.length < 3) {
      return 'Lobby name must be at least 3 characters';
    }
    if (value.length > 50) {
      return 'Lobby name must be less than 50 characters';
    }
    return null;
  }

  static String? markerTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Title is required';
    }
    if (value.length > 100) {
      return 'Title must be less than 100 characters';
    }
    return null;
  }

  static String? markerDescription(String? value) {
    if (value == null) {
      return null;
    }
    if (value.length > 500) {
      return 'Description must be less than 500 characters';
    }
    return null;
  }

  static String? comment(String? value) {
    if (value == null || value.isEmpty) {
      return 'Comment cannot be empty';
    }
    if (value.length > 300) {
      return 'Comment must be less than 300 characters';
    }
    return null;
  }

  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  static String? minLength(String? value, int minLength, {String? fieldName}) {
    if (value == null || value.length < minLength) {
      return '${fieldName ?? 'This field'} must be at least $minLength characters';
    }
    return null;
  }

  static String? maxLength(String? value, int maxLength, {String? fieldName}) {
    if (value != null && value.length > maxLength) {
      return '${fieldName ?? 'This field'} must be less than $maxLength characters';
    }
    return null;
  }

  static String? rating(int? value) {
    if (value == null) {
      return null;
    }
    if (value < 1 || value > 5) {
      return 'Rating must be between 1 and 5';
    }
    return null;
  }
}
