import 'dart:convert';

import 'package:flutter/services.dart';

/// Token dan geometri layer Figma. Setiap teks dan gambar adalah widget native.
class DesignNode {
  final Map<String, dynamic> values;
  final List<DesignNode> children;
  DesignNode(this.values, [List<DesignNode>? children])
    : children =
          children ??
          ((values['children'] as List?) ?? [])
              .map((v) => DesignNode(Map<String, dynamic>.from(v)))
              .toList();
  String get id => values['id'] ?? '';
  String get baseId => id.split('@').first;
  String get name => values['name'] ?? '';
  double get x => (values['x'] as num? ?? 0).toDouble();
  double get y => (values['y'] as num? ?? 0).toDouble();
  double get width => (values['w'] as num? ?? 0).toDouble();
  double get height => (values['h'] as num? ?? 0).toDouble();
  String? get text => values['text'];
  String get plainText =>
      text ??
      children.map((n) => n.plainText).where((s) => s.isNotEmpty).join(' ');
  String? get recordId => values['recordId'];
  Iterable<DesignNode> get walk sync* {
    yield this;
    for (final n in children) {
      yield* n.walk;
    }
  }

  DesignNode copy({
    Map<String, dynamic> values = const {},
    List<DesignNode>? children,
  }) => DesignNode({...this.values, ...values}, children ?? this.children);
  DesignNode map(DesignNode Function(DesignNode) transform) =>
      transform(copy(children: children.map((c) => c.map(transform)).toList()));
  DesignNode? find(String id) {
    for (final n in walk) {
      if (n.baseId == id) return n;
    }
    return null;
  }
}

class DesignCatalog {
  final Map<String, DesignNode> screens;
  DesignCatalog(this.screens);
  static Future<DesignCatalog> load() async {
    final index = jsonDecode(
      await rootBundle.loadString('assets/design/catalog.json'),
    ) as Map<String, dynamic>;
    final entries = await Future.wait(
      index.keys.map(
        (key) async => MapEntry(
          key,
          DesignNode(
            jsonDecode(await rootBundle.loadString('assets/design/$key.json')),
          ),
        ),
      ),
    );
    return DesignCatalog(Map.fromEntries(entries));
  }

  DesignNode operator [](String key) => screens[key]!;
}
