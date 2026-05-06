import 'dart:convert';

/// Parses QR text into participant id + optional display name.
///
/// Supported shapes:
/// - JSON: `{"id":"P1","name":"Ada"}`
/// - Pipe: `P1|Ada Lovelace`
/// - Plain id: `P1`
Map<String, String>? parseQrPayload(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map<String, dynamic>) {
      final id = decoded['id']?.toString() ??
          decoded['participantId']?.toString() ??
          decoded['participant_id']?.toString();
      final name = decoded['name']?.toString() ??
          decoded['participantName']?.toString() ??
          decoded['participant_name']?.toString() ??
          '';
      if (id != null && id.isNotEmpty) {
        return {'id': id.trim(), 'name': name.trim()};
      }
    }
  } catch (_) {
    // Not JSON — fall through.
  }

  if (trimmed.contains('|')) {
    final parts = trimmed.split('|');
    final id = parts.first.trim();
    final name =
        parts.length > 1 ? parts.sublist(1).join('|').trim() : '';
    if (id.isNotEmpty) return {'id': id, 'name': name};
  }

  return {'id': trimmed, 'name': ''};
}
