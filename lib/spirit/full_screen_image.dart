import 'dart:ui';
import 'package:flutter/material.dart';

class FullScreenImageView extends StatefulWidget {
  final String imageUrl;

  const FullScreenImageView({super.key, required this.imageUrl});

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView>
    with TickerProviderStateMixin {
  double verticalDrag = 0;
  TransformationController _controller = TransformationController();
  AnimationController? _resetController;
  AnimationController? _bounceController;
  Animation<Matrix4>? _resetAnimation;
  Animation<double>? _bounceAnimation;

  @override
  void initState() {
    super.initState();

    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    )..addListener(() {
      _controller.value = _resetAnimation!.value;
    });

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(() {
      setState(() {
        verticalDrag = _bounceAnimation!.value;
      });
    });
  }

  @override
  void dispose() {
    _resetController?.dispose();
    _bounceController?.dispose();
    _controller.dispose();
    super.dispose();
  }

  bool get isZoomed =>
      _controller.value.getMaxScaleOnAxis() > 1.01; // detect zoom

  void _animateResetScale() {
    _resetAnimation = Matrix4Tween(
      begin: _controller.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _resetController!,
      curve: Curves.easeOut,
    ));
    _resetController?.forward(from: 0);
  }

  void _bounceBack() {
    _bounceAnimation = Tween<double>(
      begin: verticalDrag,
      end: 0,
    ).animate(CurvedAnimation(
      parent: _bounceController!,
      curve: Curves.elasticOut,
    ));
    _bounceController?.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final blurAmount = (verticalDrag.abs() / 10).clamp(0.0, 20.0);
    final opacity = (1 - (verticalDrag.abs() / 300)).clamp(0.0, 1.0);
    final scaleDown = (1 - (verticalDrag.abs() / 1000)).clamp(0.8, 1.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Blurred background
          Container(color: Colors.black.withOpacity(opacity)),
          if (blurAmount > 0)
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurAmount, sigmaY: blurAmount),
              child: Container(color: Colors.transparent),
            ),

          // Gesture detection
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onVerticalDragUpdate: (details) {
              if (!isZoomed) {
                setState(() {
                  verticalDrag += details.delta.dy;
                });
              }
            },
            onVerticalDragEnd: (details) {
              if (isZoomed) {
                _animateResetScale();
              } else {
                if (verticalDrag.abs() > 150) {
                  Navigator.pop(context);
                } else {
                  _bounceBack();
                }
              }
            },
            onTap: () => Navigator.pop(context),
            child: Center(
              child: Hero(
                tag: widget.imageUrl,
                child: Transform.translate(
                  offset: Offset(0, verticalDrag),
                  child: Transform.scale(
                    scale: scaleDown,
                    child: InteractiveViewer(
                      transformationController: _controller,
                      panEnabled: true,
                      minScale: 1.0,
                      maxScale: 4.0,
                      child: Image.network(widget.imageUrl),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
