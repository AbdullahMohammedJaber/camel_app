import 'dart:async';

import 'package:flutter/material.dart';
import 'package:camel_market/util/constants/app_colors.dart';

class RandomAdPopup extends StatefulWidget {
  final String imageUrl;
  final int timeShow;
  final String? title;

  const RandomAdPopup({
    super.key,
    required this.imageUrl,
    required this.timeShow,
    this.title,
  });

  @override
  State<RandomAdPopup> createState() => _RandomAdPopupState();
}

class _RandomAdPopupState extends State<RandomAdPopup> {
  Timer? _autoCloseTimer;
  bool _autoCloseStarted = false;
  bool _imageFrameRendered = false;

  @override
  void dispose() {
    _autoCloseTimer?.cancel();
    super.dispose();
  }

  void _startAutoClose() {
    if (_autoCloseStarted || widget.timeShow <= 0) return;
    _autoCloseStarted = true;

    _autoCloseTimer = Timer(Duration(seconds: widget.timeShow), () {
      if (!mounted) return;
      Navigator.of(context).pop();
    });
  }

  void _markImageFrameRendered() {
    if (_imageFrameRendered) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _imageFrameRendered) return;
      setState(() {
        _imageFrameRendered = true;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _startAutoClose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      backgroundColor: Colors.transparent,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.width - 40,
              maxHeight: size.height * 0.75,
              minHeight: 220,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.imageUrl,
                fit: BoxFit.contain,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) {
                    _markImageFrameRendered();
                  }

                  return child;
                },
                loadingBuilder: (context, child, loadingProgress) {
                  final expectedBytes = loadingProgress?.expectedTotalBytes;
                  final loadedBytes = loadingProgress?.cumulativeBytesLoaded;
                  final progress =
                      expectedBytes == null || loadedBytes == null
                          ? null
                          : loadedBytes / expectedBytes;

                  if (loadingProgress != null || !_imageFrameRendered) {
                    return _AdLoadingIndicator(progress: progress);
                  }

                  return child;
                },
                errorBuilder: (context, error, stackTrace) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    _startAutoClose();
                  });

                  return const _AdImageError();
                },
              ),
            ),
          ),
          PositionedDirectional(
            top: -12,
            end: -12,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdLoadingIndicator extends StatelessWidget {
  final double? progress;

  const _AdLoadingIndicator({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      color: Colors.white,
      alignment: Alignment.center,
      child: SizedBox(
        width: 42,
        height: 42,
        child: CircularProgressIndicator(
          value: progress,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _AdImageError extends StatelessWidget {
  const _AdImageError();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      color: Colors.white,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textSecondary,
        size: 42,
      ),
    );
  }
}
