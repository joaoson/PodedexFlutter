import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../utils/constants.dart';

class MusicControlWidget extends StatelessWidget {
  final bool isMinimized;

  const MusicControlWidget({
    Key? key,
    this.isMinimized = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioProvider>(
      builder: (context, audioProvider, child) {
        if (isMinimized) {
          return _buildMinimizedControl(context, audioProvider);
        } else {
          return _buildExpandedControl(context, audioProvider);
        }
      },
    );
  }

  Widget _buildMinimizedControl(BuildContext context, AudioProvider audioProvider) {
    return Container(
      padding: const EdgeInsets.all(8),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.9),
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.music_note,
            color: Colors.white,
            size: 20,
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: audioProvider.toggleMusic,
            child: Icon(
              audioProvider.isMuted ? Icons.volume_off : Icons.volume_up,
              color: Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedControl(BuildContext context, AudioProvider audioProvider) {
    return Container(
      width: 320, // Fixed width to prevent overflow
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      margin: const EdgeInsets.all(AppDimensions.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.music_note,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              Expanded( // Fix: Make text flexible
                child: Text(
                  'Background Music',
                  style: AppTextStyles.subtitle1.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              Switch(
                value: audioProvider.isEnabled,
                onChanged: (value) => audioProvider.toggleEnabled(),
                activeColor: AppColors.primary,
              ),
            ],
          ),
          
          if (audioProvider.isEnabled) ...[
            const SizedBox(height: AppDimensions.paddingMedium),
            
            // Currently Playing
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingSmall),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppDimensions.borderRadiusSmall),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      audioProvider.isPlaying ? Icons.music_note : Icons.music_off,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ScrollingText(
                          text: 'Chill & Relaxing Pokémon Music',
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          audioProvider.isPlaying ? 'Playing' : 'Paused',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppDimensions.paddingSmall),
            
            // Volume Control - FIXED VERSION
            Row(
              children: [
                Icon(
                  Icons.volume_down,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 4), // Reduced spacing
                Expanded( // Fix: Make slider take available space
                  child: Slider(
                    value: audioProvider.volume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 20,
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.primary.withOpacity(0.3),
                    onChanged: audioProvider.setVolume,
                  ),
                ),
                const SizedBox(width: 4), // Reduced spacing
                Icon(
                  Icons.volume_up,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 4), // Reduced spacing
                SizedBox( // Fix: Fixed width for percentage text
                  width: 35,
                  child: Text(
                    '${(audioProvider.volume * 100).toInt()}%',
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}


// Fixed _ScrollingText widget - No more Row overflow issues
class _ScrollingText extends StatefulWidget {
  final String text;
  final TextStyle style;
  
  const _ScrollingText({
    required this.text,
    required this.style,
  });

  @override
  State<_ScrollingText> createState() => _ScrollingTextState();
}

class _ScrollingTextState extends State<_ScrollingText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _needsScrolling = false;
  double _textWidth = 0;
  double _containerWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));
  }

  void _measureAndStartScrolling() {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    _textWidth = textPainter.size.width;
    
    if (_textWidth > _containerWidth && mounted) {
      setState(() {
        _needsScrolling = true;
      });
      _controller.repeat();
    } else if (mounted) {
      setState(() {
        _needsScrolling = false;
      });
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _containerWidth = constraints.maxWidth;
        
        // Measure text on next frame if needed
        if (_textWidth == 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _measureAndStartScrolling();
          });
        }
        
        if (!_needsScrolling) {
          return Text(
            widget.text,
            style: widget.style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          );
        }

        return SizedBox(
          width: constraints.maxWidth,
          height: widget.style.fontSize! * (widget.style.height ?? 1.2),
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                // Calculate scroll distance: text width + some padding
                final scrollDistance = _textWidth + 60;
                final offset = _animation.value * scrollDistance;
                
                return Stack(
                  children: [
                    // First instance of text
                    Positioned(
                      left: -offset,
                      top: 0,
                      child: Text(
                        widget.text,
                        style: widget.style,
                        maxLines: 1,
                      ),
                    ),
                    // Second instance for seamless loop
                    Positioned(
                      left: scrollDistance - offset,
                      top: 0,
                      child: Text(
                        widget.text,
                        style: widget.style,
                        maxLines: 1,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}