import 'package:flutter/widgets.dart';
import 'package:upflow_1/core/l10n/app_strings.dart';

extension UpflowL10n on BuildContext {
  AppStrings get l10n => AppStrings.of(this);
}
