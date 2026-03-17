class VoiceRecording {
  const VoiceRecording({
    required this.id,
    required this.audioFile,
    required this.transcription,
    required this.language,
    required this.isEmergency,
    required this.confidenceScore,
    required this.keywordsDetected,
    required this.location,
    required this.createdAt,
    required this.processed,
  });

  final int id;
  final String audioFile;
  final String transcription;
  final String language;
  final bool isEmergency;
  final double? confidenceScore;
  final List<dynamic> keywordsDetected;
  final Map<String, dynamic>? location;
  final DateTime? createdAt;
  final bool processed;

  factory VoiceRecording.fromJson(Map<String, dynamic> json) {
    return VoiceRecording(
      id: (json['id'] ?? 0) as int,
      audioFile: (json['audio_file'] ?? '').toString(),
      transcription: (json['transcription'] ?? '').toString(),
      language: (json['language'] ?? 'en').toString(),
      isEmergency: (json['is_emergency'] ?? false) as bool,
      confidenceScore: json['confidence_score'] != null
          ? (json['confidence_score'] as num).toDouble()
          : null,
      keywordsDetected: (json['keywords_detected'] ?? []) as List<dynamic>,
      location: json['location'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      processed: (json['processed'] ?? false) as bool,
    );
  }
}
