import 'package:get_it/get_it.dart';

final GetIt getIt = GetIt.instance;

/// Every repository, data source and cubit is registered here as its layer
/// lands, so nothing in the app reaches for a concrete implementation directly.
Future<void> setupInjection() async {
  // Filled in step by step with the features.
}
