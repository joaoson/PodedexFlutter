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
                        Text(
                          'Chill & Relaxing Pokémon Music',
                          style: AppTextStyles.body1.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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