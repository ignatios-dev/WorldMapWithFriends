enum XpEventType {
  markerAdded,
  photoAdded,
  commentAdded,
  reactionReceived,
  achievementUnlocked,
  dailyLogin,
  firstMarkerInLobby,
  tenMarkersInLobby,
  hundredMarkersInLobby;

  int get xpValue {
    switch (this) {
      case XpEventType.markerAdded:
        return 10;
      case XpEventType.photoAdded:
        return 5;
      case XpEventType.commentAdded:
        return 3;
      case XpEventType.reactionReceived:
        return 1;
      case XpEventType.achievementUnlocked:
        return 50;
      case XpEventType.dailyLogin:
        return 5;
      case XpEventType.firstMarkerInLobby:
        return 20;
      case XpEventType.tenMarkersInLobby:
        return 50;
      case XpEventType.hundredMarkersInLobby:
        return 200;
    }
  }

  String get displayName {
    switch (this) {
      case XpEventType.markerAdded:
        return 'Added a marker';
      case XpEventType.photoAdded:
        return 'Added a photo';
      case XpEventType.commentAdded:
        return 'Left a comment';
      case XpEventType.reactionReceived:
        return 'Received a reaction';
      case XpEventType.achievementUnlocked:
        return 'Achievement unlocked';
      case XpEventType.dailyLogin:
        return 'Daily login bonus';
      case XpEventType.firstMarkerInLobby:
        return 'First marker in lobby';
      case XpEventType.tenMarkersInLobby:
        return '10 markers milestone';
      case XpEventType.hundredMarkersInLobby:
        return '100 markers milestone';
    }
  }
}

class XpEvent {
  final XpEventType type;
  final int xp;
  final DateTime timestamp;

  const XpEvent({
    required this.type,
    required this.xp,
    required this.timestamp,
  });

  factory XpEvent.fromType(XpEventType type) {
    return XpEvent(
      type: type,
      xp: type.xpValue,
      timestamp: DateTime.now(),
    );
  }
}
