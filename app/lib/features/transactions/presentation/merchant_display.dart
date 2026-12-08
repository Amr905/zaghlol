// T-430: one display name for a merchant everywhere (list, Home, detail,
// edit, InstaPay title). The parser's display field first, then the key.

/// [raw] (display name) first, then [norm]; null when both are blank.
String? merchantDisplayName(String? raw, String? norm) {
  if (raw != null && raw.trim().isNotEmpty) return raw;
  if (norm != null && norm.trim().isNotEmpty) return norm;
  return null;
}
