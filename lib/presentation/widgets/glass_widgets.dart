import 'package:flutter/material.dart';

/// Glassmorphic panel with frosted glass effect
class GlassPanel extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigmaX;
  final double blurSigmaY;
  final Color? backgroundColor;
  final Border? border;
  
  const GlassPanel({
    Key? key,
    required this.child,
    this.borderRadius = 24,
    this.blurSigmaX = 10,
    this.blurSigmaY = 10,
    this.backgroundColor,
    this.border,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = backgroundColor ?? 
      (isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.7));
    
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigmaX, sigmaY: blurSigmaY),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                baseColor.withOpacity(0.8),
                baseColor.withOpacity(0.5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: border ?? Border.all(
              color: isDark 
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.1),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Material(
            color: Colors.transparent,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Animated tool wheel that expands from FAB
class AnimatedToolWheel extends StatefulWidget {
  final List<ToolItem> tools;
  final Function(ToolItem)? onToolSelected;
  final bool isOpen;
  final VoidCallback? onToggle;
  
  const AnimatedToolWheel({
    Key? key,
    required this.tools,
    this.onToolSelected,
    this.isOpen = false,
    this.onToggle,
  }) : super(key: key);
  
  @override
  State<AnimatedToolWheel> createState() => _AnimatedToolWheelState();
}

class _AnimatedToolWheelState extends State<AnimatedToolWheel>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    if (widget.isOpen) {
      _controller.forward();
    }
  }
  
  @override
  void didUpdateWidget(AnimatedToolWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isOpen != oldWidget.isOpen) {
      if (widget.isOpen) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Tool buttons in circular arrangement
        ..._buildToolButtons(),
        
        // Main FAB
        ScaleTransition(
          scale: _scaleAnimation,
          child: RotationTransition(
            turns: _rotationAnimation,
            child: FloatingActionButton(
              onPressed: widget.onToggle,
              heroTag: 'tool_wheel_fab',
              child: Icon(widget.isOpen ? Icons.close : Icons.add),
            ),
          ),
        ),
      ],
    );
  }
  
  List<Widget> _buildToolButtons() {
    final radius = 100.0;
    final angleStep = (2 * 3.14159) / widget.tools.length;
    
    return widget.tools.asMap().entries.map((entry) {
      final index = entry.key;
      final tool = entry.value;
      final angle = index * angleStep - (3.14159 / 2); // Start from top
      
      return AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final progress = _controller.value;
          final distance = radius * progress;
          final x = distance * cos(angle);
          final y = distance * sin(angle);
          
          return Transform.translate(
            offset: Offset(x, y),
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: _ToolButton(
                tool: tool,
                onTap: () => widget.onToolSelected?.call(tool),
              ),
            ),
          );
        },
      );
    }).toList();
  }
}

class _ToolButton extends StatelessWidget {
  final ToolItem tool;
  final VoidCallback? onTap;
  
  const _ToolButton({
    Key? key,
    required this.tool,
    this.onTap,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: tool.gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: AppColors.getShadows(3),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(tool.icon, color: Colors.white, size: 24),
            if (tool.label != null)
              Text(
                tool.label!,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

/// Tool item for the animated wheel
class ToolItem {
  final IconData icon;
  final String? label;
  final List<Color> gradientColors;
  final String id;
  
  const ToolItem({
    required this.icon,
    this.label,
    required this.gradientColors,
    required this.id,
  });
  
  static const pen = ToolItem(
    icon: Icons.edit,
    label: 'Pen',
    gradientColors: AppColors.primaryGradient,
    id: 'pen',
  );
  
  static const highlighter = ToolItem(
    icon: Icons.highlight,
    label: 'Highlight',
    gradientColors: AppColors.accentGradient,
    id: 'highlighter',
  );
  
  static const eraser = ToolItem(
    icon: Icons.auto_fix_normal,
    label: 'Eraser',
    gradientColors: AppColors.infoGradient,
    id: 'eraser',
  );
  
  static const shape = ToolItem(
    icon: Icons.draw,
    label: 'Shape',
    gradientColors: [Colors.orange, Colors.deepOrange],
    id: 'shape',
  );
  
  static const note = ToolItem(
    icon: Icons.sticky_note_2,
    label: 'Note',
    gradientColors: [Colors.teal, Colors.green],
    id: 'note',
  );
  
  static const bookmark = ToolItem(
    icon: Icons.bookmark_border,
    label: 'Bookmark',
    gradientColors: [Colors.purple, Colors.deepPurple],
    id: 'bookmark',
  );
}

/// HSL Color Picker with circular design
class HSLColorPicker extends StatefulWidget {
  final Color initialColor;
  final Function(Color)? onColorChanged;
  final bool showOpacity;
  
  const HSLColorPicker({
    Key? key,
    this.initialColor = Colors.blue,
    this.onColorChanged,
    this.showOpacity = true,
  }) : super(key: key);
  
  @override
  State<HSLColorPicker> createState() => _HSLColorPickerState();
}

class _HSLColorPickerState extends State<HSLColorPicker> {
  late HSLColor _hslColor;
  double _opacity = 1.0;
  
  @override
  void initState() {
    super.initState();
    _hslColor = HSLColor.fromColor(widget.initialColor);
  }
  
  void _notifyColorChange() {
    final color = _hslColor.withAlpha(_opacity).toColor();
    widget.onColorChanged?.call(color);
    
    // Haptic feedback
    HapticFeedback.lightImpact();
  }
  
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Color wheel
        SizedBox(
          width: 200,
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Hue ring
              SizedBox(
                width: 200,
                height: 200,
                child: GestureDetector(
                  onPanUpdate: (details) {
                    final center = Offset(100, 100);
                    final pos = details.localPosition;
                    final angle = (pos - center).direction;
                    setState(() {
                      _hslColor = _hslColor.withHue((angle + 3.14159) / 6.28318 * 360);
                      _notifyColorChange();
                    });
                  },
                  child: Transform.rotate(
                    angle: -0.5 * 3.14159,
                    child: ShaderMask(
                      shaderCallback: (bounds) => SweepGradient(
                        colors: [
                          Colors.red,
                          Colors.yellow,
                          Colors.green,
                          Colors.cyan,
                          Colors.blue,
                          Colors.purple,
                          Colors.red,
                        ],
                      ).createShader(bounds),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Saturation/Lightness circle
              Center(
                child: GestureDetector(
                  onPanUpdate: (details) {
                    setState(() {
                      _hslColor = _hslColor
                        .withSaturation(details.delta.dx / 100)
                        .withLightness(-details.delta.dy / 100);
                      _notifyColorChange();
                    });
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          _hslColor.toColor(),
                          Colors.white,
                          Colors.black,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              
              // Selected color preview
              Center(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _hslColor.withAlpha(_opacity).toColor(),
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: AppColors.getShadows(2),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Opacity slider
        if (widget.showOpacity) ...[
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 8,
              thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12),
            ),
            child: Slider(
              value: _opacity,
              onChanged: (value) {
                setState(() => _opacity = value);
                _notifyColorChange();
              },
            ),
          ),
        ],
        
        // Preset colors
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            Colors.red,
            Colors.orange,
            Colors.amber,
            Colors.green,
            Colors.teal,
            Colors.blue,
            Colors.indigo,
            Colors.purple,
          ].map((color) => GestureDetector(
            onTap: () {
              setState(() {
                _hslColor = HSLColor.fromColor(color);
                _notifyColorChange();
              });
            },
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
          )).toList(),
        ),
      ],
    );
  }
}

/// Shimmer loading placeholder
class ShimmerPlaceholder extends StatelessWidget {
  final double width;
  final double height;
  final BorderRadius? borderRadius;
  
  const ShimmerPlaceholder({
    Key? key,
    this.width = double.infinity,
    this.height = 100,
    this.borderRadius,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surface,
      ),
      child: Shimmer.fromColors(
        baseColor: Theme.of(context).colorScheme.surface,
        highlightColor: Theme.of(context).colorScheme.surface.withOpacity(0.5),
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? BorderRadius.circular(12),
            color: Colors.grey.shade300,
          ),
        ),
      ),
    );
  }
}
