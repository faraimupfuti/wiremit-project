/// A six-digit code is valid unless it is the brief's deliberate failure code.
bool isWalletCodeValid(String value) => RegExp(r'^\d{6}$').hasMatch(value) && value != '000000';
