import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/wellness_advisor.dart';
import '../network/network_providers.dart';

final wellnessAdvisorProvider = Provider<WellnessAdvisor>(
  (ref) => WellnessAdvisor(ref.watch(apiClientProvider).dio),
);
