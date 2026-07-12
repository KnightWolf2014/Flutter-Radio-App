import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:radio_app/core/theme/app_theme.dart';
import 'package:radio_app/features/stations/presentation/controllers/stations_provider.dart';

class StationSearchBar extends ConsumerStatefulWidget {
  const StationSearchBar({super.key});

  @override
  ConsumerState<StationSearchBar> createState() => _StationSearchBarState();
}

class _StationSearchBarState extends ConsumerState<StationSearchBar> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 450), () {
      ref.read(stationSearchQueryProvider.notifier).setQuery(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _controller.clear();
    ref.read(stationSearchQueryProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final currentQuery = ref.watch(stationSearchQueryProvider);
    final selectedCountry = ref.watch(countryFilterProvider);

    final hasQuery = currentQuery.isNotEmpty || _controller.text.isNotEmpty;
    final isWorldwide = selectedCountry.code == null;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onChanged: _onChanged,
            onSubmitted: (value) {
              _debounce?.cancel();
              ref.read(stationSearchQueryProvider.notifier).setQuery(value);
            },
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search stations...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: hasQuery
                  ? IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: BorderSide(
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(22),
                borderSide: const BorderSide(
                  color: AppTheme.primaryLight,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        PopupMenuButton<CountryFilter>(
          tooltip: 'Filter by country',
          color: AppTheme.card,
          elevation: 8,
          offset: const Offset(0, 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          onSelected: (country) {
            ref.read(countryFilterProvider.notifier).selectCountry(country);
          },
          itemBuilder: (context) {
            return countryFilters.map((country) {
              final isSelected = selectedCountry.code == country.code;

              return PopupMenuItem<CountryFilter>(
                value: country,
                child: Container(
                  width: 180,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primary.withOpacity(0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    country.label,
                    style: TextStyle(
                      color: isSelected
                          ? AppTheme.primaryLight
                          : AppTheme.textPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList();
          },
          child: Container(
            height: 56,
            constraints: const BoxConstraints(
              minWidth: 92,
              maxWidth: 122,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isWorldwide
                  ? AppTheme.card
                  : AppTheme.primary.withOpacity(0.18),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isWorldwide
                    ? Colors.white.withOpacity(0.08)
                    : AppTheme.primaryLight,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.public_rounded,
                  size: 20,
                  color: isWorldwide
                      ? AppTheme.textSecondary
                      : AppTheme.primaryLight,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    isWorldwide ? 'World' : selectedCountry.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isWorldwide
                          ? AppTheme.textSecondary
                          : AppTheme.primaryLight,
                      fontWeight:
                          isWorldwide ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 20,
                  color: isWorldwide
                      ? AppTheme.textSecondary
                      : AppTheme.primaryLight,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}