import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../models/radio_station.dart';

class StationCard extends StatelessWidget {
  final RadioStation station;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      if (station.country.isNotEmpty) station.country,
      if (station.language.isNotEmpty) station.language,
    ];

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              _StationLogo(imageUrl: station.favicon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitleParts.isEmpty
                          ? 'Live radio station'
                          : subtitleParts.join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (station.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        station.tags,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.primaryLight,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  IconButton(
                    onPressed: onFavoritePressed,
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite
                          ? Colors.pinkAccent
                          : AppTheme.textSecondary,
                    ),
                  ),
                  const Icon(
                    Icons.play_circle_fill_rounded,
                    color: AppTheme.primaryLight,
                    size: 34,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationLogo extends StatelessWidget {
  final String imageUrl;

  const _StationLogo({
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl.trim().isNotEmpty;

    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.16),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const Icon(
                Icons.radio_rounded,
                color: AppTheme.primaryLight,
              ),
              placeholder: (_, __) => const Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          : const Icon(
              Icons.radio_rounded,
              color: AppTheme.primaryLight,
            ),
    );
  }
}