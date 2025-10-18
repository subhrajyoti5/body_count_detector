import 'package:flutter/material.dart';

/// Custom pull-to-refresh indicator with smooth animation
class CustomRefreshIndicator extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final Widget child;
  final Color color;

  const CustomRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.color = Colors.purple,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color,
      backgroundColor: Theme.of(context).cardColor,
      strokeWidth: 3,
      displacement: 40,
      triggerMode: RefreshIndicatorTriggerMode.onEdge,
      child: child,
    );
  }
}

/// Animated card for list items
class AnimatedListCard extends StatelessWidget {
  final Widget child;
  final int index;
  final Duration delay;

  const AnimatedListCard({
    required this.child,
    required this.index,
    this.delay = const Duration(milliseconds: 50),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 50)),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Form field with real-time validation feedback
class ValidatedTextField extends StatefulWidget {
  final String label;
  final String? Function(String?) validator;
  final TextEditingController controller;
  final int? maxLines;
  final TextInputType keyboardType;
  final String? hint;

  const ValidatedTextField({
    required this.label,
    required this.validator,
    required this.controller,
    this.maxLines,
    this.keyboardType = TextInputType.text,
    this.hint,
    super.key,
  });

  @override
  State<ValidatedTextField> createState() => _ValidatedTextFieldState();
}

class _ValidatedTextFieldState extends State<ValidatedTextField> {
  String? _error;
  bool _isTouched = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          maxLines: widget.maxLines ?? 1,
          keyboardType: widget.keyboardType,
          onChanged: (value) {
            if (_isTouched) {
              setState(() {
                _error = widget.validator(value);
              });
            }
          },
          onSubmitted: (value) {
            setState(() {
              _isTouched = true;
              _error = widget.validator(value);
            });
          },
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _isTouched && _error != null
                    ? Colors.red
                    : Colors.grey.withValues(alpha: 0.3),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color:
                    _isTouched && _error != null ? Colors.red : Colors.purple,
              ),
            ),
            suffixIcon: _isTouched
                ? Icon(
                    _error == null ? Icons.check_circle : Icons.error,
                    color: _error == null ? Colors.green : Colors.red,
                  )
                : null,
          ),
          onTap: () {
            setState(() => _isTouched = true);
          },
        ),
        if (_isTouched && _error != null) ...[
          const SizedBox(height: 4),
          Text(
            _error!,
            style: const TextStyle(
              color: Colors.red,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }
}

/// Performance optimization: Lazy load images
class LazyImage extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;

  const LazyImage({
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    super.key,
  });

  @override
  State<LazyImage> createState() => _LazyImageState();
}

class _LazyImageState extends State<LazyImage> {
  late bool _imageLoaded;

  @override
  void initState() {
    super.initState();
    _imageLoaded = false;
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        widget.imagePath as dynamic,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;

          return AnimatedOpacity(
            opacity: _imageLoaded ? 1 : 0,
            duration: const Duration(milliseconds: 300),
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[300],
            child: const Icon(Icons.error),
          );
        },
      ),
    );
  }
}
