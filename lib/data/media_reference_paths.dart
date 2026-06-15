import 'package:path_provider/path_provider.dart';

class ToolRoomMediaReferencePaths {
  const ToolRoomMediaReferencePaths._();

  static const toolRoomMediaRoot = 'tool_room_handoff_media';

  static String normalizeRelativeMediaRef(String mediaRef) {
    final trimmed = mediaRef.trim();
    if (trimmed.isEmpty) {
      return 'deterministic-media-empty';
    }
    final withoutScheme = trimmed.contains('://')
        ? trimmed.split('://').last.replaceAll(':', '_')
        : trimmed;
    final noLeadingSlash = withoutScheme.replaceFirst(RegExp(r'^/+'), '');
    return noLeadingSlash.replaceAll('..', '_');
  }

  static bool isRelativeMediaRef(String mediaRef) {
    return mediaRef.isNotEmpty &&
        !mediaRef.startsWith('/') &&
        !mediaRef.contains('://') &&
        !mediaRef.split('/').contains('..');
  }

  static Future<String> rebuildFullMediaPath(String mediaRef) async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final relativeRef = normalizeRelativeMediaRef(mediaRef);
    return '${documentsDir.path}/$toolRoomMediaRoot/$relativeRef';
  }
}
