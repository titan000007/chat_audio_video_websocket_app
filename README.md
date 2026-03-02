WebRTC Call Flow

Caller connects to Socket.IO and emits user_join

Server stores userId with socket reference

Caller requests mic/camera permission

Creates SDP Offer

Emits call_user (callType, offer, targetUserId)

Server forwards request to callee as incoming_call

Incoming call screen opens

Ringtone starts

Callee accepts the call

Creates SDP Answer

Emits call_accepted

ICE candidates are exchanged via ice_candidate

Required for NAT traversal

Once ICE connection succeeds

Direct P2P connection established

Audio/Video streaming starts

When call_ended is emitted

PeerConnection closes

Ringtone stops

Call screen dismisses

🧩 Flutter Architecture
🔔 RingtoneService

Built using audioplayers

Handles incoming & outgoing ringtones

Implemented as a GetxService singleton

📞 IncomingCallScreen

Animated video background

Caller information display

Accept / Reject buttons

Auto-dismiss if caller cancels

🎛 CallController (GetX)

Manages WebRTC session

Offer / Answer creation

ICE candidate exchange

Media stream handling

Call termination

🔌 SocketService (GetX)

Maintains Socket.IO connection

Listens to signaling events

Routes events to CallController

