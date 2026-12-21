/// Roda todas as áreas num só build:
/// `flutter test integration_test/all_tests.dart -d <aparelho>`
/// (permission_denied_test.dart precisa da permissão negada, por isso fica de fora).
library;

import 'app_basics_test.dart' as app_basics;
import 'manual_mode_test.dart' as manual_mode;
import 'pause_test.dart' as pause;
import 'presets_and_sliders_test.dart' as presets_and_sliders;
import 'schedule_test.dart' as schedule;
import 'smart_adjustment_test.dart' as smart_adjustment;

void main() {
  app_basics.main();
  manual_mode.main();
  presets_and_sliders.main();
  schedule.main();
  smart_adjustment.main();
  pause.main();
}
