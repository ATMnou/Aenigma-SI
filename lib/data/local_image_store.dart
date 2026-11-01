import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../screens/image_adjust_screen.dart';

/// 캐릭터/커버/대화 프로필 이미지를 앱 전용 저장 공간에 복사해서 보관한다.
/// 원본 파일이 임시 경로(모바일 갤러리 캐시 등)에 있어도 앱 재실행 후 깨지지 않도록
/// 고른 이미지를 항상 로컬로 복사한 뒤 그 경로를 반환한다.
class LocalImageStore {
  static const _imageTypeGroup = XTypeGroup(
    label: 'images',
    extensions: ['jpg', 'jpeg', 'png', 'gif', 'webp'],
  );

  /// 이미지를 선택하고 위치·확대 조절 편집기를 거쳐 앱 저장 공간에 복사한 뒤
  /// 새 경로를 반환한다. 선택 취소 or 편집 취소하면 null.
  ///
  /// [context]를 주면 고른 이미지를 [ImageAdjustScreen]으로 연다(위치·확대 조절).
  /// [aspect](가로/세로)는 편집기 프레임의 기본 비율이다. context가 없으면
  /// 편집기 없이 기존처럼 바로 저장한다.
  Future<String?> pickAndSave(String prefix, {BuildContext? context, double? aspect}) async {
    final picked = await openFile(acceptedTypeGroups: [_imageTypeGroup]);
    if (picked == null) return null;

    var bytes = await picked.readAsBytes();
    var ext = p.extension(picked.name).isEmpty ? '.png' : p.extension(picked.name);

    if (context != null && context.mounted) {
      final adjusted = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          builder: (_) => ImageAdjustScreen(imageBytes: bytes, initialAspect: aspect),
        ),
      );
      if (adjusted == null) return null; // 편집 취소
      bytes = adjusted;
      ext = '.png'; // 편집기 출력은 PNG
    }

    final dir = await getApplicationSupportDirectory();
    final imagesDir = Directory(p.join(dir.path, 'images'));
    await imagesDir.create(recursive: true);

    final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile = File(p.join(imagesDir.path, fileName));
    await savedFile.writeAsBytes(bytes);
    return savedFile.path;
  }

  /// 이미 메모리에 있는 이미지 바이트(가져오기 등으로 얻은 것)를 앱 저장 공간에 저장하고
  /// 새 경로를 반환한다. [pickAndSave]와 달리 파일 선택 다이얼로그를 띄우지 않는다.
  Future<String> saveBytes(String prefix, Uint8List bytes, {String ext = '.png'}) async {
    final dir = await getApplicationSupportDirectory();
    final imagesDir = Directory(p.join(dir.path, 'images'));
    await imagesDir.create(recursive: true);

    final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedFile = File(p.join(imagesDir.path, fileName));
    await savedFile.writeAsBytes(bytes);
    return savedFile.path;
  }
}
