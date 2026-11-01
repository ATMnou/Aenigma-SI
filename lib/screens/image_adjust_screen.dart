import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// 이미지 추가 시 위치(팬)와 확대(줌)를 조절하는 전체 화면 편집기.
///
/// 프레임(뷰포트) 비율은 [initialAspect](가로/세로)로 시작하고, 아래 칩으로 언제든
/// 바꿀 수 있다. 확인하면 프레임에 보이는 영역을 원본 해상도 그대로 잘라
/// PNG 바이트로 돌려준다. 취소하면 null.
class ImageAdjustScreen extends StatefulWidget {
  const ImageAdjustScreen({super.key, required this.imageBytes, this.initialAspect});

  final Uint8List imageBytes;

  /// 뷰포트 기본 비율(가로/세로). null이면 원본 비율.
  final double? initialAspect;

  @override
  State<ImageAdjustScreen> createState() => _ImageAdjustScreenState();
}

class _ImageAdjustScreenState extends State<ImageAdjustScreen> {
  static const _zoomSliderMax = 8.0;

  final _transformer = TransformationController();

  ui.Image? _image;
  Size _imageSize = Size.zero;
  Size _viewportSize = Size.zero;

  /// 뷰포트 비율(가로/세로). null이면 원본 비율.
  double? _aspect;

  /// 원본을 뷰포트에 꽉 차게 두는 기본 배율(InteractiveViewer 스케일 1 기준).
  double _coverScale = 1;

  /// 마지막으로 프레임을 중앙 정렬했을 때의 뷰포트 크기. 크기가 바뀌면(비율 칩
  /// 변경, 이미지 로드, 리사이즈) 다시 중앙 정렬한다.
  Size? _lastResetViewport;

  @override
  void initState() {
    super.initState();
    _aspect = widget.initialAspect;
    _decode();
  }

  @override
  void dispose() {
    _transformer.dispose();
    super.dispose();
  }

  Future<void> _decode() async {
    final codec = await ui.instantiateImageCodec(widget.imageBytes);
    final frame = await codec.getNextFrame();
    _image = frame.image;
    _imageSize = Size(_image!.width.toDouble(), _image!.height.toDouble());
    if (mounted) setState(() {});
  }

  Size get _imageAspect => _imageSize == Size.zero ? const Size.square(1) : _imageSize;

  /// 현재 선택된 뷰포트 비율(가로/세로).
  double get _currentAspect => _aspect ?? _imageAspect.width / _imageAspect.height;

  /// 가용 영역과 비율로 뷰포트 크기를 정한다.
  Size _viewportFor(Size available) {
    final ratio = _currentAspect;
    var width = available.width;
    var height = width / ratio;
    if (height > available.height) {
      height = available.height;
      width = height * ratio;
    }
    return Size(width, height);
  }

  /// 원본을 뷰포트에 꽉 차게 두는 스케일(BoxFit.cover).
  double _coverScaleFor(Size viewport) {
    if (_imageSize == Size.zero || viewport == Size.zero) return 1;
    return max(viewport.width / _imageSize.width, viewport.height / _imageSize.height);
  }

  /// 이미지가 프레임을 완전히 덮도록 이동/확대를 제한한다.
  void _clampTransform() {
    final viewport = _viewportSize;
    if (viewport == Size.zero || _imageSize == Size.zero) return;
    final transform = _transformer.value;
    final scale = transform.getMaxScaleOnAxis();
    final childWidth = _imageSize.width * _coverScale * scale;
    final childHeight = _imageSize.height * _coverScale * scale;
    var tx = transform.getTranslation().x;
    var ty = transform.getTranslation().y;
    tx = childWidth <= viewport.width
        ? (viewport.width - childWidth) / 2
        : tx.clamp(viewport.width - childWidth, 0.0);
    ty = childHeight <= viewport.height
        ? (viewport.height - childHeight) / 2
        : ty.clamp(viewport.height - childHeight, 0.0);
    if (tx != transform.getTranslation().x || ty != transform.getTranslation().y) {
      _transformer.value = Matrix4.identity()
        ..translateByDouble(tx, ty, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }
  }

  /// 확대를 [zoom]으로 바꾼다(프레임 중심 기준).
  void _setZoom(double zoom) {
    final viewport = _viewportSize;
    final center = Offset(viewport.width / 2, viewport.height / 2);
    final transform = _transformer.value;
    final translation = Offset(
      transform.getTranslation().x,
      transform.getTranslation().y,
    );
    final currentScale = transform.getMaxScaleOnAxis();
    final ratio = zoom / currentScale;
    final newTranslation = center - (center - translation) * ratio;
    _transformer.value = Matrix4.identity()
      ..translateByDouble(newTranslation.dx, newTranslation.dy, 0, 1)
      ..scaleByDouble(zoom, zoom, 1, 1);
    _clampTransform();
  }

  double get _currentZoom =>
      _viewportSize == Size.zero ? 1 : _transformer.value.getMaxScaleOnAxis();

  void _reset() {
    final viewport = _viewportSize;
    if (viewport == Size.zero || _imageSize == Size.zero) return;
    final coverScale = _coverScaleFor(viewport);
    _coverScale = coverScale;
    _transformer.value = Matrix4.identity()
      ..translateByDouble(
        (viewport.width - _imageSize.width * coverScale) / 2,
        (viewport.height - _imageSize.height * coverScale) / 2,
        0,
        1,
      )
      ..scaleByDouble(coverScale, coverScale, 1, 1);
    _clampTransform();
  }

  /// 프레임에 보이는 영역을 원본 해상도로 잘라 PNG 바이트로 만든다.
  Future<Uint8List?> _render() async {
    final image = _image;
    final viewport = _viewportSize;
    if (image == null || viewport == Size.zero) return null;

    final inverse = Matrix4.inverted(_transformer.value);
    final topLeft = MatrixUtils.transformPoint(inverse, Offset.zero);
    final bottomRight = MatrixUtils.transformPoint(
      inverse,
      Offset(viewport.width, viewport.height),
    );
    final crop = Rect.fromPoints(
      Offset(topLeft.dx / _coverScale, topLeft.dy / _coverScale),
      Offset(bottomRight.dx / _coverScale, bottomRight.dy / _coverScale),
    ).intersect(Rect.fromLTWH(0, 0, _imageSize.width, _imageSize.height));
    if (crop.isEmpty || crop.width < 1 || crop.height < 1) return null;

    final outWidth = crop.width.round().clamp(1, 4096);
    final outHeight = (crop.height * (outWidth / crop.width)).round().clamp(1, 4096);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.clipRect(Rect.fromLTWH(0, 0, outWidth.toDouble(), outHeight.toDouble()));
    final scaleX = outWidth / crop.width;
    final scaleY = outHeight / crop.height;
    canvas.translate(-crop.left * scaleX, -crop.top * scaleY);
    canvas.scale(scaleX, scaleY);
    canvas.drawImageRect(
      image,
      crop,
      crop,
      Paint()..filterQuality = FilterQuality.high,
    );
    final rendered = await recorder.endRecording().toImage(outWidth, outHeight);
    final data = await rendered.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  }

  Future<void> _confirm() async {
    final bytes = await _render();
    if (mounted) Navigator.of(context).pop(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: const Color(0xFF101010),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          l10n.imageAdjustTitle,
          style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _reset();
              setState(() {});
            },
            child: Text(
              l10n.imageAdjustReset,
              style: const TextStyle(color: Colors.white70, fontSize: 13.5),
            ),
          ),
        ],
      ),
      body: _image == null
          ? const Center(child: CircularProgressIndicator(color: Colors.white70))
          : LayoutBuilder(
              builder: (context, constraints) {
                final available = Size(constraints.maxWidth, constraints.maxHeight);
                _viewportSize = _viewportFor(available);
                _coverScale = _coverScaleFor(_viewportSize);
                // 프레임 크기가 바뀔 때마다(첫 레이아웃·비율 변경·리사이즈) 이미지를
                // 프레임 중앙에 꽉 차게 되돌려 놓는다. 그렇지 않으면 이전 프레임
                // 기준의 transform이 남아 이미지가 한쪽에 붙어 보인다.
                if (_lastResetViewport != _viewportSize) {
                  _lastResetViewport = _viewportSize;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _reset();
                    if (mounted) setState(() {});
                  });
                }
                return Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: SizedBox.fromSize(
                              size: _viewportSize,
                              child: InteractiveViewer(
                                transformationController: _transformer,
                                constrained: false,
                                boundaryMargin: const EdgeInsets.all(double.infinity),
                                minScale: 1,
                                maxScale: _zoomSliderMax,
                                panEnabled: true,
                                scaleEnabled: true,
                                onInteractionEnd: (_) {
                                  _clampTransform();
                                  if (mounted) setState(() {});
                                },
                                child: SizedBox.fromSize(
                                  size: Size(
                                    _imageSize.width * _coverScale,
                                    _imageSize.height * _coverScale,
                                  ),
                                  child: RawImage(
                                    image: _image,
                                    fit: BoxFit.fill,
                                    width: _imageSize.width * _coverScale,
                                    height: _imageSize.height * _coverScale,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _buildControls(l10n),
                  ],
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _confirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                l10n.commonConfirm,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControls(AppLocalizations l10n) {
    final aspects = <(String, double?)>[
      (l10n.imageAdjustAspectOriginal, null),
      ('1:1', 1.0),
      ('4:3', 4 / 3),
      ('3:4', 3 / 4),
      ('16:9', 16 / 9),
      ('2:3', 2 / 3),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (label, value) in aspects)
                ChoiceChip(
                  label: Text(label, style: const TextStyle(fontSize: 12)),
                  selected: _aspect == value,
                  onSelected: (_) => setState(() => _aspect = value),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.zoom_out, color: Colors.white54, size: 18),
              Expanded(
                child: Slider(
                  value: _currentZoom.clamp(1, _zoomSliderMax),
                  min: 1,
                  max: _zoomSliderMax,
                  onChanged: (v) {
                    _setZoom(v);
                    setState(() {});
                  },
                ),
              ),
              const Icon(Icons.zoom_in, color: Colors.white54, size: 18),
              SizedBox(
                width: 44,
                child: Text(
                  '${_currentZoom.toStringAsFixed(1)}x',
                  textAlign: TextAlign.end,
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
