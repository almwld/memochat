import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

enum CallType { audio, video }

enum CallStatus {
  calling,
  ringing,
  connected,
  ended,
  missed,
  rejected,
  busy,
  cancelled,
}

extension CallStatusActivity on CallStatus {
  bool get isActive =>
      this == CallStatus.calling ||
      this == CallStatus.ringing ||
      this == CallStatus.connected;
}

class CallModel extends Equatable {
  final String id;
  final String chatId;
  final String callerId;
  final String callerName;
  final String receiverId;
  final String receiverName;
  final String? callerPhotoUrl;
  final String? receiverPhotoUrl;
  final String? liveKitRoomName;
  final CallType callType;
  final CallStatus status;
  final String mediaStatus;
  final Timestamp? startedAt;
  final Timestamp? acceptedAt;
  final Timestamp? connectedAt;
  final Timestamp? mediaConnectedAt;
  final Timestamp? endedAt;
  final int? durationSeconds;
  final bool isAnswered;
  final bool isVideoCall;
  final Map<String, dynamic>? metadata;
  final List<String> participants;

  const CallModel({
    required this.id,
    required this.chatId,
    required this.callerId,
    required this.callerName,
    required this.receiverId,
    required this.receiverName,
    this.callerPhotoUrl,
    this.receiverPhotoUrl,
    required this.callType,
    this.status = CallStatus.calling,
    this.mediaStatus = 'idle',
    this.startedAt,
    this.acceptedAt,
    this.connectedAt,
    this.mediaConnectedAt,
    this.endedAt,
    this.durationSeconds,
    this.isAnswered = false,
    this.metadata,
    required this.participants,
    this.liveKitRoomName,
    this.isVideoCall = false,
  });

  factory CallModel.fromFirestore(String id, Map<String, dynamic> data) {
    return CallModel(
      id: id,
      chatId: data['chatId']?.toString() ?? '',
      callerId: data['callerId']?.toString() ?? '',
      callerName: data['callerName']?.toString() ?? '',
      callerPhotoUrl: data['callerPhotoUrl']?.toString(),
      receiverId: data['receiverId']?.toString() ?? '',
      receiverName: data['receiverName']?.toString() ?? '',
      receiverPhotoUrl: data['receiverPhotoUrl']?.toString(),
      callType: data['callType'] == 'video' ? CallType.video : CallType.audio,
      status: CallStatus.values.firstWhere(
        (value) => value.name == data['status'],
        orElse: () => CallStatus.calling,
      ),
      mediaStatus: data['mediaStatus']?.toString() ?? 'idle',
      startedAt: data['startedAt'] as Timestamp?,
      acceptedAt: data['acceptedAt'] as Timestamp?,
      connectedAt: data['connectedAt'] as Timestamp?,
      mediaConnectedAt: data['mediaConnectedAt'] as Timestamp?,
      endedAt: data['endedAt'] as Timestamp?,
      durationSeconds: (data['durationSeconds'] as num?)?.toInt(),
      isAnswered: data['isAnswered'] == true,
      metadata: data['metadata'] is Map
          ? Map<String, dynamic>.from(data['metadata'] as Map)
          : const <String, dynamic>{},
      participants: data['participants'] is List
          ? List<String>.from(data['participants'] as List)
          : [
              data['callerId']?.toString() ?? '',
              data['receiverId']?.toString() ?? '',
            ].where((value) => value.isNotEmpty).toList(),
      liveKitRoomName:
          (data['liveKitRoomName'] ?? data['roomName'])?.toString(),
      isVideoCall: data['isVideoCall'] == true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'chatId': chatId,
        'callerId': callerId,
        'callerName': callerName,
        'callerPhotoUrl': callerPhotoUrl,
        'receiverId': receiverId,
        'receiverName': receiverName,
        'receiverPhotoUrl': receiverPhotoUrl,
        'callType': callType.name,
        'status': status.name,
        'mediaStatus': mediaStatus,
        'startedAt': startedAt ?? FieldValue.serverTimestamp(),
        'acceptedAt': acceptedAt,
        'connectedAt': connectedAt,
        'mediaConnectedAt': mediaConnectedAt,
        'endedAt': endedAt,
        'durationSeconds': durationSeconds,
        'isAnswered': isAnswered,
        'metadata': metadata,
        'participants': participants,
        'liveKitRoomName': liveKitRoomName,
        'isVideoCall': isVideoCall,
      };

  bool get isActive =>
      status == CallStatus.calling ||
      status == CallStatus.ringing ||
      status == CallStatus.connected;

  bool get isAudioCall => callType == CallType.audio;
  bool get isVideoCallType => callType == CallType.video;

  @override
  List<Object?> get props => [
        id,
        chatId,
        callerId,
        callerName,
        receiverId,
        receiverName,
        callType,
        status,
        mediaStatus,
        startedAt,
        acceptedAt,
        connectedAt,
        mediaConnectedAt,
        endedAt,
        durationSeconds,
        isAnswered,
        metadata,
        participants,
        liveKitRoomName,
        isVideoCall,
      ];
}
