import 'package:shared_preferences/shared_preferences.dart';
import 'lib/core/constants/app_strings.dart';

void main() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(AppStrings.hasSeenOnboarding);
  print('Onboarding flag has been reset. Restart the app to see onboarding pages.');
}
