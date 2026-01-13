import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

typedef StreamStateCallback = void Function(MediaStream stream);

class SignalingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  StreamStateCallback? onAddRemoteStream;

  // STUN Servers to get ICE candidates
  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };

  final Map<String, dynamic> _constraints = {
    'mandatory': {'OfferToReceiveAudio': true, 'OfferToReceiveVideo': true},
    'optional': [],
  };

  // 1. Create a Call (Offer)
  Future<String> createCall(String callerId, String calleeId) async {
    final callDoc = _firestore.collection('calls').doc();
    _peerConnection = await createPeerConnection(_config, _constraints);

    // Add Local Stream
    _localStream?.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    // Listen for Remote Stream
    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        onAddRemoteStream?.call(event.streams[0]);
      }
    };

    // Listen for ICE Candidates and upload to Firestore
    _peerConnection!.onIceCandidate = (candidate) {
      callDoc.collection('callerCandidates').add(candidate.toMap());
    };

    // Create Offer
    RTCSessionDescription offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    await callDoc.set({
      'callerId': callerId,
      'calleeId': calleeId,
      'offer': offer.toMap(),
      'status': 'offering', // offering, answering, connected, ended
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Listen for Answer
    callDoc.snapshots().listen((snapshot) async {
      if (snapshot.exists) {
        final data = snapshot.data();
        if (_peerConnection!.signalingState ==
                RTCSignalingState.RTCSignalingStateHaveLocalOffer &&
            data != null &&
            data['answer'] != null) {
          var answer = RTCSessionDescription(
            data['answer']['sdp'],
            data['answer']['type'],
          );
          await _peerConnection!.setRemoteDescription(answer);
        }
      }
    });

    // Listen for Callee Candidates
    callDoc.collection('calleeCandidates').snapshots().listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          _peerConnection!.addCandidate(
            RTCIceCandidate(
              data!['candidate'],
              data['sdpMid'],
              data['sdpMLineIndex'],
            ),
          );
        }
      }
    });

    return callDoc.id;
  }

  // 2. Join a Call (Answer)
  Future<void> joinCall(String callId) async {
    final callDoc = _firestore.collection('calls').doc(callId);
    _peerConnection = await createPeerConnection(_config, _constraints);

    // Add Local Stream
    _localStream?.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    // Listen for Remote Stream
    _peerConnection!.onTrack = (event) {
      if (event.streams.isNotEmpty) {
        onAddRemoteStream?.call(event.streams[0]);
      }
    };

    // Ice Candidates
    _peerConnection!.onIceCandidate = (candidate) {
      callDoc.collection('calleeCandidates').add(candidate.toMap());
    };

    // Get Offer
    final docSnapshot = await callDoc.get();
    if (docSnapshot.exists) {
      final data = docSnapshot.data();
      var offer = RTCSessionDescription(
        data!['offer']['sdp'],
        data['offer']['type'],
      );

      await _peerConnection!.setRemoteDescription(offer);

      // Create Answer
      final answer = await _peerConnection!.createAnswer();
      await _peerConnection!.setLocalDescription(answer);

      await callDoc.update({'answer': answer.toMap(), 'status': 'connected'});

      // Listen for Caller Candidates
      callDoc.collection('callerCandidates').snapshots().listen((snapshot) {
        for (var change in snapshot.docChanges) {
          if (change.type == DocumentChangeType.added) {
            final data = change.doc.data();
            _peerConnection!.addCandidate(
              RTCIceCandidate(
                data!['candidate'],
                data['sdpMid'],
                data['sdpMLineIndex'],
              ),
            );
          }
        }
      });
    }
  }

  // 3. Open User Media
  Future<void> openUserMedia(
    RTCVideoRenderer localRenderer,
    RTCVideoRenderer remoteRenderer,
  ) async {
    final stream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': true,
    }); // For simulator, video might fail if no camera

    _localStream = stream;
    localRenderer.srcObject = _localStream;

    onAddRemoteStream = ((stream) {
      remoteRenderer.srcObject = stream;
    });
  }

  // 4. Hangup
  Future<void> hangUp(String? callId) async {
    if (_localStream != null) {
      _localStream!.getTracks().forEach((track) => track.stop());
      _localStream!.dispose();
      _localStream = null;
    }

    if (_peerConnection != null) {
      _peerConnection!.close();
      _peerConnection = null;
    }

    if (callId != null) {
      await _firestore.collection('calls').doc(callId).update({
        'status': 'ended',
      });
    }
  }
}
