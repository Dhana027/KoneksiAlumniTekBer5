import 'dart:io';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fp_tekber_kel5/core/services/progress_repository.dart';
import 'package:fp_tekber_kel5/core/figma/design_node.dart';

export 'dart:io';
export 'dart:convert';

export 'package:flutter/material.dart';
export 'package:flutter_test/flutter_test.dart';
export 'package:intl/date_symbol_data_local.dart';
export 'package:fp_tekber_kel5/app/progress/app_state.dart';
export 'package:fp_tekber_kel5/app/progress/app_view.dart';
export 'package:fp_tekber_kel5/core/services/progress_repository.dart';
export 'package:fp_tekber_kel5/core/figma/design_node.dart';
export 'package:fp_tekber_kel5/core/figma/design_canvas.dart';

KoneksiRepository fixture() => KoneksiRepository(
  local:
      (jsonDecode(
        File('assets/design/demo-data.json').readAsStringSync(),
      ) as Map<String, dynamic>).map(
        (k, v) => MapEntry(
          k,
          (v as List).map((r) => Map<String, dynamic>.from(r)).toList(),
        ),
      ),
);

late DesignCatalog catalog;
void prepareFigmaTests() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
    catalog = await DesignCatalog.load();
  });
}
