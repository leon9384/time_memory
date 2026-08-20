// 系统分享服务 —— 导出数据分享和文件选择

import 'dart:io';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/anniversary.dart';
import '../models/settings.dart';
import 'import_service.dart';

class ExportData {
  ExportData({
    required this.anniversaries,
    this.settings,
  });

  final List<Anniversary> anniversaries;
  final AppSettings? settings;

  Map<String, dynamic> toJson() => {
        'anniversaries': anniversaries.map((a) => a.toJson()).toList(),
        if (settings != null) 'settings': settings!.toJson(),
        'exportedAt': DateTime.now().toIso8601String(),
      };

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());
}

class ShareService {
  ShareService._();
  static final instance = ShareService._();

  /// 生成导出数据
  ExportData generateExportData(List<Anniversary> anniversaries, AppSettings? settings) {
    return ExportData(
      anniversaries: anniversaries,
      settings: settings,
    );
  }

  /// 通过系统分享导出
  Future<bool> exportViaShare(ExportData data) async {
    try {
      final tempDir = await getTemporaryDirectory();
      const filename = 'time-memory-export.json';
      final file = File('${tempDir.path}/$filename');
      await file.writeAsString(data.toJsonString());

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: '时忆数据备份',
        text: '这是时忆应用的数据备份文件',
      );

      return true;
    } catch (e) {
      return false;
    }
  }

  /// 保存到本地文件（通过文件选择器让用户选择保存位置）
  Future<bool> exportToLocalFile(ExportData data) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final now = DateTime.now();
      final dateStr = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      final filename = 'time-memory-export-$dateStr.json';
      final tempFile = File('${tempDir.path}/$filename');
      await tempFile.writeAsString(data.toJsonString());

      // 复制到用户选择的目录
      final result = await FilePicker.platform.saveFile(
        dialogTitle: '保存数据备份',
        fileName: filename,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: await tempFile.readAsBytes(),
      );

      return result != null;
    } catch (e) {
      return false;
    }
  }

  /// 从本地文件选择导入
  Future<ImportPayload?> importFromFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.single;
      if (file.path == null) {
        return null;
      }

      final content = await File(file.path!).readAsString();
      final parsed = jsonDecode(content);
      final validateResult = validateImportPayload(parsed);

      if (validateResult is ValidateOk) {
        return validateResult.data;
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  /// 从 JSON 文本导入（粘贴方式）
  ImportPayload? importFromText(String jsonText) {
    try {
      final parsed = jsonDecode(jsonText);
      final validateResult = validateImportPayload(parsed);

      if (validateResult is ValidateOk) {
        return validateResult.data;
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
