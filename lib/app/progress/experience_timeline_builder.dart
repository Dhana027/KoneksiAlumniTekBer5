import 'dart:math' as math;

import 'package:intl/intl.dart';

import '../../core/figma/design_node.dart';

/// Builds a dynamic experience timeline from the existing DIR-02 Figma node.
///
/// Pass the `div.timeline` node (ID `2481:8784`) and the selected person's
/// `experience_history` rows. One timeline entry is created per experience.
/// The final entry has no connector line below its dot.
DesignNode buildExperienceTimeline(
  DesignNode timeline,
  List<Map<String, dynamic>> experiences,
) {
  final sortedExperiences = List<Map<String, dynamic>>.from(experiences)
    ..sort((a, b) {
      final aDate = (a['start_date'] ?? '').toString();
      final bDate = (b['start_date'] ?? '').toString();
      return bDate.compareTo(aDate);
    });

  if (sortedExperiences.isEmpty) {
    return timeline.copy(
      values: {'h': 34.0},
      children: [
        DesignNode({
          'id': 'experience-empty-message',
          'name': 'text',
          'x': 0.0,
          'y': 0.0,
          'w': timeline.width,
          'h': 34.0,
          'fontSize': 13.0,
          'color': 0xff7b858b,
          'text': 'Belum ada riwayat pengalaman.',
        }),
      ],
    );
  }

  if (timeline.children.isEmpty) return timeline;

  // The first Figma row is the reusable visual template for every entry.
  final template = timeline.children.first;
  final renderedRows = <DesignNode>[];
  var nextY = 0.0;

  for (var index = 0; index < sortedExperiences.length; index++) {
    final experience = sortedExperiences[index];
    final isLast = index == sortedExperiences.length - 1;
    final prefix = 'dynamic-experience-$index';

    final position = _experienceText(experience['position'], 'Pengalaman');
    final organization = _experienceText(experience['organization'], '');
    final description = _experienceText(experience['description'], '');
    final startDate = _experienceDate(experience['start_date']);

    // The description sits below the title and organization in the Figma
    // template. Estimate line count so longer descriptions can grow vertically.
    final descriptionLines = description.isEmpty
        ? 1
        : math.max(1, (description.length / 42).ceil());
    final descriptionHeight = description.isEmpty
        ? 18.0
        : (descriptionLines * 18.0);
    final rowHeight = 58.0 + descriptionHeight;

    final textByBaseId = <String, String>{
      '2481:8792': position,
      '2481:8794': startDate,
      '2481:8796': organization,
      '2481:8798': description,
    };

    DesignNode? cloneNode(DesignNode source) {
      // A connector is only drawn between entries, never after the final dot.
      if (isLast && source.name == 'div.line') return null;

      final clonedChildren = <DesignNode>[];
      for (final child in source.children) {
        final clone = cloneNode(child);
        if (clone != null) clonedChildren.add(clone);
      }

      final changes = <String, dynamic>{
        'id': '$prefix-${source.baseId}',
      };

      final replacementText = textByBaseId[source.baseId];
      if (replacementText != null) {
        changes['text'] = replacementText;
      }

      if (source.name == 'div.rail') {
        changes['h'] = rowHeight;
      } else if (source.name == 'div.line') {
        changes['h'] = math.max(0.0, rowHeight - source.y);
      } else if (source.name == 'div.col' &&
          source.baseId == '2481:8789') {
        changes['h'] = rowHeight;
      } else if (source.name == 'span.body') {
        changes['h'] = descriptionHeight;
      } else if (source.baseId == '2481:8798') {
        changes['h'] = descriptionHeight;
      }

      return source.copy(values: changes, children: clonedChildren);
    }

    final clonedRow = cloneNode(template);
    if (clonedRow != null) {
      renderedRows.add(
        clonedRow.copy(values: {'y': nextY, 'h': rowHeight}),
      );
      nextY += rowHeight;
    }
  }

  return timeline.copy(
    values: {'h': nextY},
    children: renderedRows,
  );
}

String _experienceText(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String _experienceDate(dynamic value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '');
  if (parsed == null) return '';
  return DateFormat('d MMM yyyy', 'id_ID').format(parsed.toLocal());
}
