import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';

/// Gambar soal/pilihan dari website, dengan status memuat dan tombol muat
/// ulang bila koneksi terputus.
class ExamImage extends StatefulWidget {
  const ExamImage({
    super.key,
    required this.url,
    this.semanticLabel,
    this.fit = BoxFit.contain,
    this.zoomable = false,
  });

  final String url;
  final String? semanticLabel;
  final BoxFit fit;

  /// Ketuk untuk melihat gambar lebih besar.
  final bool zoomable;

  @override
  State<ExamImage> createState() => _ExamImageState();
}

class _ExamImageState extends State<ExamImage> {
  int _attempt = 0;

  void _retry() {
    imageCache.evict(NetworkImage(widget.url));
    setState(() => _attempt++);
  }

  void _openZoom() {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(AppSpacing.lg),
        child: Stack(
          children: [
            InteractiveViewer(
              maxScale: 5,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Image.network(widget.url, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              right: AppSpacing.xs,
              top: AppSpacing.xs,
              child: IconButton(
                tooltip: 'Tutup',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(LucideIcons.x),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.network(
      widget.url,
      key: ValueKey('${widget.url}#$_attempt'),
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ImagePlaceholder(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _ImagePlaceholder(
        child: TextButton.icon(
          onPressed: _retry,
          icon: const Icon(LucideIcons.refreshCw, size: 16),
          label: const Text('Muat ulang gambar'),
        ),
      ),
    );
    if (!widget.zoomable) return image;
    return GestureDetector(onTap: _openZoom, child: image);
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.lavenderSoft,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: child,
    );
  }
}
