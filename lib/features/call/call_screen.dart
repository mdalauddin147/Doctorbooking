import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../core/services/signaling_service.dart';

class CallScreen extends StatefulWidget {
  final String callerId;
  final String calleeId;
  final String? callId; // If joining, pass callId. If creating, null.
  final bool isCaller;

  const CallScreen({
    super.key,
    required this.callerId,
    required this.calleeId,
    this.callId,
    this.isCaller = true,
  });

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  final SignalingService _signalingService = SignalingService();
  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  String? _roomId;
  bool _isMicOn = true;
  bool _isCameraOn = true;

  @override
  void initState() {
    super.initState();
    _localRenderer.initialize();
    _remoteRenderer.initialize();
    _initCall();
  }

  Future<void> _initCall() async {
    await _signalingService.openUserMedia(_localRenderer, _remoteRenderer);

    if (widget.isCaller) {
      _roomId = await _signalingService.createCall(
        widget.callerId,
        widget.calleeId,
      );
      setState(() {});
    } else {
      _roomId = widget.callId;
      if (_roomId != null) {
        await _signalingService.joinCall(_roomId!);
      }
    }
  }

  @override
  void dispose() {
    _signalingService.hangUp(_roomId);
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    super.dispose();
  }

  void _toggleMic() {
    // Logic to mute audio track
    setState(() => _isMicOn = !_isMicOn);
    // _signalingService.toggleMic(_isMicOn); // Needs implementation in Service
  }

  void _toggleCamera() {
    setState(() => _isCameraOn = !_isCameraOn);
    // _signalingService.toggleCamera(_isCameraOn);
  }

  void _endCall() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Remote Video (Full Screen)
          Positioned.fill(
            child: RTCVideoView(
              _remoteRenderer,
              objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
            ),
          ),

          // Overlay Gradient for better visibility of controls
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          ),

          // Local Video (Floating)
          Positioned(
            right: 20,
            top: 60,
            child: Container(
              width: 110,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: RTCVideoView(
                  _localRenderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              ),
            ),
          ),

          // Controls
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildControlButton(
                    icon: _isMicOn ? Icons.mic_rounded : Icons.mic_off_rounded,
                    isActive: _isMicOn,
                    onTap: _toggleMic,
                  ),
                  _buildControlButton(
                    icon: Icons.call_end_rounded,
                    isActive: false,
                    isEndCall: true,
                    onTap: _endCall,
                  ),
                  _buildControlButton(
                    icon: _isCameraOn
                        ? Icons.videocam_rounded
                        : Icons.videocam_off_rounded,
                    isActive: _isCameraOn,
                    onTap: _toggleCamera,
                  ),
                ],
              ),
            ),
          ),

          // Connecting Status
          if (_roomId == null)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      "Connecting...",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
    bool isEndCall = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isEndCall
              ? Colors.red
              : isActive
              ? Colors.white
              : Colors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isEndCall
              ? Colors.white
              : isActive
              ? Colors.black
              : Colors.white,
          size: 28,
        ),
      ),
    );
  }
}
