class NotificationPreferences {
  bool masterNotifications;
  bool postNotifications;
  bool notesNotifications;
  bool announcementNotifications;
  bool connectionNotifications;
  bool scheduleNotifications;

  NotificationPreferences({
    this.masterNotifications = true,
    this.postNotifications = true,
    this.notesNotifications = true,
    this.announcementNotifications = true,
    this.connectionNotifications = true,
    this.scheduleNotifications = true,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      masterNotifications: json['master_notifications'] == 1 ||
          json['master_notifications'] == true,
      postNotifications:
          json['post_notifications'] == 1 || json['post_notifications'] == true,
      notesNotifications: json['notes_notifications'] == 1 ||
          json['notes_notifications'] == true,
      announcementNotifications: json['announcement_notifications'] == 1 ||
          json['announcement_notifications'] == true,
      connectionNotifications: json['connection_notifications'] == 1 ||
          json['connection_notifications'] == true,
      scheduleNotifications: json['schedule_notifications'] == 1 ||
          json['schedule_notifications'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'master_notifications': masterNotifications,
        'post_notifications': postNotifications,
        'notes_notifications': notesNotifications,
        'announcement_notifications': announcementNotifications,
        'connection_notifications': connectionNotifications,
        'schedule_notifications': scheduleNotifications,
      };

  NotificationPreferences copyWith({
    bool? masterNotifications,
    bool? postNotifications,
    bool? notesNotifications,
    bool? announcementNotifications,
    bool? connectionNotifications,
    bool? scheduleNotifications,
  }) {
    return NotificationPreferences(
      masterNotifications: masterNotifications ?? this.masterNotifications,
      postNotifications: postNotifications ?? this.postNotifications,
      notesNotifications: notesNotifications ?? this.notesNotifications,
      announcementNotifications:
          announcementNotifications ?? this.announcementNotifications,
      connectionNotifications:
          connectionNotifications ?? this.connectionNotifications,
      scheduleNotifications:
          scheduleNotifications ?? this.scheduleNotifications,
    );
  }
}
