import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/home_preview_data.dart';

/// Static prototype data. Supabase-backed repositories are added after UI approval.
final homePreviewProvider = Provider<HomePreviewData>(
  (ref) => HomePreviewData.prototype,
);
