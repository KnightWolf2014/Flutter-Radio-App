class RadioStation {
  final String id;
  final String name;
  final String streamUrl;
  final String favicon;
  final String country;
  final String countryCode;
  final String language;
  final String tags;
  final int votes;

  const RadioStation({
    required this.id,
    required this.name,
    required this.streamUrl,
    required this.favicon,
    required this.country,
    required this.countryCode,
    required this.language,
    required this.tags,
    required this.votes,
  });

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    final resolvedUrl = json['url_resolved']?.toString() ?? '';
    final rawUrl = json['url']?.toString() ?? '';

    return RadioStation(
      id: json['stationuuid']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString().trim().isNotEmpty == true
          ? json['name'].toString()
          : 'Unknown station',
      streamUrl: resolvedUrl.isNotEmpty
          ? resolvedUrl
          : json['streamUrl']?.toString() ?? rawUrl,
      favicon: json['favicon']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      countryCode:
          json['countrycode']?.toString() ??
          json['countryCode']?.toString() ??
          '',
      language: json['language']?.toString() ?? '',
      tags: json['tags']?.toString() ?? '',
      votes: int.tryParse(json['votes']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'streamUrl': streamUrl,
      'favicon': favicon,
      'country': country,
      'countryCode': countryCode,
      'language': language,
      'tags': tags,
      'votes': votes,
    };
  }

  bool get hasValidStream => streamUrl.trim().isNotEmpty;
}
