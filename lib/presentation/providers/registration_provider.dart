import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegistrationState {
  final String fullName;
  final DateTime? dob;
  final int? age;
  final String placeOfBirth;
  final String fatherName;
  final String gender;

  final String nomineeName;
  final String nomineeRelationship;

  final String username;
  final String password;
  final int pinLength;
  final String pinTypeLabel;
  final String pin;

  final String address;
  final String aadhaarNumber;
  final String mobileNumber;

  final int currentStep;
  final bool isLoading;
  final String? errorMessage;

  const RegistrationState({
    this.fullName = '',
    this.dob,
    this.age,
    this.placeOfBirth = '',
    this.fatherName = '',
    this.gender = 'male',
    this.nomineeName = '',
    this.nomineeRelationship = '',
    this.username = '',
    this.password = '',
    this.pinLength = 6,
    this.pinTypeLabel = '6-Digit',
    this.pin = '',
    this.address = '',
    this.aadhaarNumber = '',
    this.mobileNumber = '',
    this.currentStep = 1,
    this.isLoading = false,
    this.errorMessage,
  });

  RegistrationState copyWith({
    String? fullName,
    DateTime? dob,
    int? age,
    String? placeOfBirth,
    String? fatherName,
    String? gender,
    String? nomineeName,
    String? nomineeRelationship,
    String? username,
    String? password,
    int? pinLength,
    String? pinTypeLabel,
    String? pin,
    String? address,
    String? aadhaarNumber,
    String? mobileNumber,
    int? currentStep,
    bool? isLoading,
    String? errorMessage,
  }) {
    return RegistrationState(
      fullName: fullName ?? this.fullName,
      dob: dob ?? this.dob,
      age: age ?? this.age,
      placeOfBirth: placeOfBirth ?? this.placeOfBirth,
      fatherName: fatherName ?? this.fatherName,
      gender: gender ?? this.gender,
      nomineeName: nomineeName ?? this.nomineeName,
      nomineeRelationship: nomineeRelationship ?? this.nomineeRelationship,
      username: username ?? this.username,
      password: password ?? this.password,
      pinLength: pinLength ?? this.pinLength,
      pinTypeLabel: pinTypeLabel ?? this.pinTypeLabel,
      pin: pin ?? this.pin,
      address: address ?? this.address,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      currentStep: currentStep ?? this.currentStep,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class RegistrationNotifier extends StateNotifier<RegistrationState> {
  RegistrationNotifier() : super(const RegistrationState());

  void setFullName(String v) => state = state.copyWith(fullName: v);
  void setPlaceOfBirth(String v) => state = state.copyWith(placeOfBirth: v);
  void setFatherName(String v) => state = state.copyWith(fatherName: v);
  void setGender(String v) => state = state.copyWith(gender: v);

  void setDob(DateTime dob) {
    final now = DateTime.now();
    final age = now.year - dob.year -
      ((now.month < dob.month || (now.month == dob.month && now.day < dob.day)) ? 1 : 0);
    state = state.copyWith(dob: dob, age: age);
  }

  void setNomineeName(String v) => state = state.copyWith(nomineeName: v);
  void setNomineeRelationship(String v) => state = state.copyWith(nomineeRelationship: v);

  void setUsername(String v) => state = state.copyWith(username: v.trim().toLowerCase());
  void setPassword(String v) => state = state.copyWith(password: v);
  void setPin(String v) => state = state.copyWith(pin: v);

  void setPinType(int length) {
    state = state.copyWith(
      pinLength: length,
      pinTypeLabel: length == 6 ? '6-Digit' : '4-Digit',
    );
  }

  void setAddress(String v) => state = state.copyWith(address: v);
  void setAadhaar(String v) => state = state.copyWith(aadhaarNumber: v.replaceAll(' ', ''));
  void setMobile(String v) => state = state.copyWith(mobileNumber: v);

  void setStep(int step) => state = state.copyWith(currentStep: step);
  void setLoading(bool v) => state = state.copyWith(isLoading: v);
  void setError(String? v) => state = state.copyWith(errorMessage: v);

  void clearError() {
    state = RegistrationState(
      fullName: state.fullName,
      dob: state.dob,
      age: state.age,
      placeOfBirth: state.placeOfBirth,
      fatherName: state.fatherName,
      gender: state.gender,
      nomineeName: state.nomineeName,
      nomineeRelationship: state.nomineeRelationship,
      username: state.username,
      password: state.password,
      pinLength: state.pinLength,
      pinTypeLabel: state.pinTypeLabel,
      pin: state.pin,
      address: state.address,
      aadhaarNumber: state.aadhaarNumber,
      mobileNumber: state.mobileNumber,
      currentStep: state.currentStep,
      isLoading: state.isLoading,
      errorMessage: null,
    );
  }

  String? validateStep1() {
    if (state.fullName.trim().isEmpty) return 'Please enter your full name';
    if (state.dob == null) return 'Please select your date of birth';
    if (state.placeOfBirth.trim().isEmpty) return 'Please enter your place of birth';
    if (state.fatherName.trim().isEmpty) return "Please enter your father's name";
    return null;
  }

  String? validateStep2() {
    if (state.nomineeName.trim().isEmpty) return 'Please enter nominee name';
    if (state.nomineeRelationship.trim().isEmpty) return 'Please select nominee relationship';
    return null;
  }

  String? validateStep3() {
    if (state.username.trim().isEmpty) return 'Please enter a username';
    if (state.username.length < 4) return 'Username must be at least 4 characters';
    if (!RegExp(r'^[a-z0-9_\.]+$').hasMatch(state.username)) {
      return 'Username can only contain letters, numbers, _ and .';
    }
    if (state.password.isEmpty) return 'Please enter a password';
    if (state.password.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(state.password)) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!RegExp(r'[0-9]').hasMatch(state.password)) {
      return 'Password must contain at least one number';
    }
    if (!RegExp(r'[!@#\$&*~]').hasMatch(state.password)) {
      return 'Password must contain at least one special character';
    }
    if (state.pin.isEmpty) return 'Please enter your PIN';
    if (state.pin.length != state.pinLength) {
      return 'PIN must be exactly ${state.pinLength} digits';
    }
    if (!RegExp(r'^\d+$').hasMatch(state.pin)) {
      return 'PIN must contain only digits';
    }
    return null;
  }

  String? validateStep4() {
    if (state.address.trim().isEmpty) return 'Please enter your address';
    if (state.aadhaarNumber.length != 12) return 'Aadhaar must be 12 digits';
    if (!RegExp(r'^\d{12}$').hasMatch(state.aadhaarNumber)) {
      return 'Aadhaar must contain only digits';
    }
    if (state.mobileNumber.length != 10) return 'Mobile number must be 10 digits';
    if (!RegExp(r'^\d{10}$').hasMatch(state.mobileNumber)) {
      return 'Mobile number must contain only digits';
    }
    return null;
  }

  void reset() => state = const RegistrationState();
}

final registrationProvider =
  StateNotifierProvider<RegistrationNotifier, RegistrationState>(
    (ref) => RegistrationNotifier(),
  );

class CurrentProfileNotifier extends StateNotifier<Map<String, dynamic>?> {
  CurrentProfileNotifier() : super(null);

  void setProfile(Map<String, dynamic>? profile) {
    state = profile;
  }
}

final currentProfileProvider = StateNotifierProvider<CurrentProfileNotifier, Map<String, dynamic>?>(
  (ref) => CurrentProfileNotifier(),
);
