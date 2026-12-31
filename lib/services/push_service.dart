import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final data = message.data;
  if (data['type'] != 'incoming_voip_call') return;

  final params = CallKitParams(
    id: data['callId'] ?? '',
    nameCaller: data['callerName'] ?? 'VoIP Call',
    appName: 'Phone',
    handle: data['callerIdentifier'] ?? '',
    type: 0,
    duration: 30000,
    textAccept: 'Accept / Принять',
    textDecline: 'Decline / Отклонить',
    android: const AndroidParams(
      isCustomNotification: true,
      isShowLogo: false,
      ringtonePath: 'system_ringtone_default',
      backgroundColor: '#0A0A0D',
      actionColor: '#14B95E',
      incomingCallNotificationChannelName: 'Incoming VoIP Calls',
    ),
  );
  await FlutterCallkitIncoming.showCallkitIncoming(params);
}

class PushService {
  static Future<void> init({
    required void Function(String callId) onIncomingCallId,
    required void Function(String token) onTokenRefresh,
  }) async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: true, sound: true, badge: true);

    messaging.onTokenRefresh.listen(onTokenRefresh);

    FirebaseMessaging.onMessage.listen((msg) {
      if (msg.data['type'] == 'incoming_voip_call') {
        final callId = msg.data['callId'] as String? ?? '';
        if (callId.isNotEmpty) onIncomingCallId(callId);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      if (msg.data['type'] == 'incoming_voip_call') {
        final callId = msg.data['callId'] as String? ?? '';
        if (callId.isNotEmpty) onIncomingCallId(callId);
      }
    });

    FlutterCallkitIncoming.onEvent.listen((event) {
      if (event == null) return;
      final callId = event.body['id'] as String? ?? '';
      if (callId.isEmpty) return;
      if (event.event == Event.actionCallAccept ||
          event.event == Event.actionCallIncoming) {
        onIncomingCallId(callId);
      }
    });
  }
}