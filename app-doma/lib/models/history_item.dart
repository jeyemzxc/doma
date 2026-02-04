import '../services/ml_service.dart';

class HistoryItem {
  final PredictionResult prediction;
  final DateTime createdAt;

  HistoryItem({required this.prediction, DateTime? createdAt})
    : createdAt = createdAt ?? DateTime.now();

  String get timeLabel {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      final mins = difference.inMinutes;
      return '${mins}m ago';
    } else if (difference.inHours < 24) {
      final hours = difference.inHours;
      return '${hours}h ago';
    } else if (difference.inDays < 7) {
      final days = difference.inDays;
      return '${days}d ago';
    } else {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks}w ago';
    }
  }
}
