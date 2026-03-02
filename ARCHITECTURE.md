# 🏗️ Chat App Architecture

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    Two-User Real-Time Chat                      │
└─────────────────────────────────────────────────────────────────┘

                         ┌──────────────────┐
                         │  Node.js Server  │
                         │  (port 3001)     │
                         └────────┬─────────┘
                                  │
                    ┌─────────────┼─────────────┐
                    │             │             │
            ┌───────▼────────┐    │    ┌────────▼────────┐
            │  Socket.IO     │    │    │   REST API      │
            │  WebSocket     │    │    │   (Express)     │
            │  Server        │    │    │                 │
            └───────┬────────┘    │    └────────┬────────┘
                    │             │             │
        ┌───────────┼─────────────┼─────────────┘
        │           │             │
        │      ┌────▼─────┐      │
        │      │ User Mgmt │      │
        │      └───────────┘      │
        │                         │
    ┌───▼──────────────────────────▼────┐
    │   Connected Users Map              │
    │ {socketId → userId, userName}      │
    └───────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────┐
│                 Flutter Apps (Multiple Devices)                 │
└─────────────────────────────────────────────────────────────────┘

Device 1 (Raj Kumar)              Device 2 (Priya Singh)
┌──────────────────────┐         ┌──────────────────────┐
│   Flutter App        │         │   Flutter App        │
│                      │         │                      │
│ ┌──────────────────┐ │         │ ┌──────────────────┐ │
│ │ Welcome Screen   │ │         │ │ Welcome Screen   │ │
│ │ (Enter name)     │ │         │ │ (Enter name)     │ │
│ └────────┬─────────┘ │         │ └────────┬─────────┘ │
│          │           │         │          │           │
│ ┌────────▼─────────┐ │         │ ┌────────▼─────────┐ │
│ │ User Selection   │ │         │ │ User Selection   │ │
│ │ Screen           │ │         │ │ Screen           │ │
│ └────────┬─────────┘ │         │ └────────┬─────────┘ │
│          │           │         │          │           │
│ ┌────────▼─────────┐ │         │ ┌────────▼─────────┐ │
│ │ Chat Screen      │ │         │ │ Chat Screen      │ │
│ │ (Send/Receive)   │ │         │ │ (Send/Receive)   │ │
│ └────────┬─────────┘ │         │ └────────┬─────────┘ │
│          │           │         │          │           │
│ ┌────────▼─────────┐ │         │ ┌────────▼─────────┐ │
│ │ Socket.IO Client │ │         │ │ Socket.IO Client │ │
│ │ (WebSocket)      │ │         │ │ (WebSocket)      │ │
│ └────────┬─────────┘ │         │ └────────┬─────────┘ │
└──────────┼───────────┘         └──────────┼───────────┘
           │ WebSocket                      │ WebSocket
           └──────────────┬─────────────────┘
                          │
                   ┌──────▼──────┐
                   │ Socket.IO   │
                   │ Server      │
                   │ (port 3001) │
                   └─────────────┘
```

---

## Data Flow - Send Message

```
User A Types Message
         │
         ▼
┌─────────────────┐
│ Text Controller │
│ "Hello Priya!"  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Send Button     │
│ Clicked         │
└────────┬────────┘
         │
         ▼
┌──────────────────────────────┐
│ ChatController.sendMessage() │
└────────┬─────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│ Validate:                       │
│ - Not empty                     │
│ - Connected                     │
│ - Recipient selected            │
└────────┬────────────────────────┘
         │
         ▼
┌───────────────────────────────────┐
│ Create Message Object             │
│ {                                 │
│   id, text, sender, timestamp,    │
│   senderId, senderName,           │
│   recipientId                     │
│ }                                 │
└────────┬──────────────────────────┘
         │
         ▼
┌──────────────────────────────┐
│ Add to Local Messages List   │
│ (Instant feedback to user)   │
└────────┬─────────────────────┘
         │
         ▼
┌────────────────────────────────────┐
│ Emit Socket Event:                 │
│ socket.emit('send_message', data)  │
└────────┬───────────────────────────┘
         │
         ▼ (Over WebSocket)
    ┌────────────────────┐
    │ Node.js Server     │
    │ Receives event     │
    └────────┬───────────┘
             │
             ▼
    ┌─────────────────────────────┐
    │ Find recipient in            │
    │ connectedUsers Map           │
    │ (by recipientId)             │
    └────────┬────────────────────┘
             │
             ▼
    ┌──────────────────────────────┐
    │ Get recipient's socket ID    │
    │ io.to(recipientSocketId)     │
    └────────┬─────────────────────┘
             │
             ▼
    ┌──────────────────────────────┐
    │ Emit to recipient:           │
    │ receive_message event        │
    └────────┬─────────────────────┘
             │
             ▼ (Over WebSocket)
    ┌─────────────────┐
    │ User B Device   │
    │ Socket client   │
    │ receives event  │
    └────────┬────────┘
             │
             ▼
    ┌──────────────────────┐
    │ Parse JSON data      │
    │ Create Message obj   │
    └────────┬─────────────┘
             │
             ▼
    ┌──────────────────────┐
    │ Add to messages list │
    │ (Observable/Reactive)│
    └────────┬─────────────┘
             │
             ▼
    ┌──────────────────────┐
    │ UI Auto-Updates!     │
    │ (GetX Reactive)      │
    │                      │
    │ Message appears in   │
    │ chat bubble on       │
    │ left side            │
    └──────────────────────┘

Message successfully delivered! ✅
```

---

## Component Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Flutter App Structure                  │
└─────────────────────────────────────────────────────────┘

main.dart
    ├── MyApp (GetMaterialApp)
    │   │
    │   ├── Initialize Services
    │   │   └── SocketService (GetxService)
    │   │
    │   └── Home: WelcomeScreen
    │
    ├── Views Layer
    │   ├── welcome_screen.dart
    │   ├── user_selection_screen.dart
    │   └── chat_screen.dart
    │
    ├── Controllers Layer (GetxController)
    │   └── chat_controller.dart
    │       ├── Messages management
    │       ├── Recipient management
    │       └── UI logic
    │
    ├── Services Layer
    │   └── socket_service.dart
    │       ├── Socket connection
    │       ├── User join/leave
    │       ├── Message send/receive
    │       └── Typing indicators
    │
    ├── Models Layer
    │   └── chat_model.dart
    │       └── Message class
    │
    └── Widgets Layer
        └── chat_bubble.dart
            └── Message display widget
```

---

## State Management Flow (GetX)

```
┌─────────────────────────────────────────┐
│        GetX Reactive Variables          │
└─────────────────────────────────────────┘

SocketService (Permanent Service)
    ├── messages: RxList<Message>      ← Observable list
    ├── isConnected: RxBool            ← Connection status
    ├── userName: RxString             ← Current user name
    ├── userId: RxInt                  ← Current user ID
    ├── recipientName: RxString        ← Chat partner name
    ├── recipientId: RxInt             ← Chat partner ID
    └── onlineUsers: RxList            ← Connected users

         ↓ Injected into Controller

ChatController (GetxController)
    ├── messageController: TextEditingController
    ├── scrollController: ScrollController
    ├── isTyping: RxBool
    ├── isSending: RxBool
    └── Getters for SocketService properties

         ↓ Used in UI

ChatScreen (GetView<ChatController>)
    ├── Obx (Observer boxes)
    │   ├── Watches messages list
    │   ├── Watches connection status
    │   ├── Watches recipient name
    │   └── Auto-rebuilds when data changes
    │
    └── ListView.builder
        └── Rebuilds message list when messages RxList changes
```

---

## Socket.IO Event Flow

```
Socket Events Exchange Between Client and Server

CLIENT SENDS              SERVER PROCESSES         SERVER SENDS TO OTHER CLIENT
┌──────────────┐         ┌──────────────┐        ┌──────────────┐
│ user_join    │ ──────→ │ Store in     │ ───→  │ user_online  │
│ (userId,     │         │ connectedUsers       │ (userId,     │
│  userName)   │         │ Map                  │  userName)   │
└──────────────┘         └──────────────┘        └──────────────┘

┌──────────────┐         ┌──────────────┐        ┌──────────────┐
│ send_message │ ──────→ │ Find         │ ───→  │receive_message
│ (to recipient)         │ recipient's  │       │ (from sender)│
│              │         │ socket       │        │              │
└──────────────┘         └──────────────┘        └──────────────┘

┌──────────────┐         ┌──────────────┐        ┌──────────────┐
│ typing       │ ──────→ │ Find         │ ───→  │user_typing   │
│              │         │ recipient    │        │              │
└──────────────┘         └──────────────┘        └──────────────┘

┌──────────────┐         ┌──────────────┐        ┌──────────────┐
│ disconnect   │ ──────→ │ Remove from  │ ───→  │user_offline  │
│              │         │ connectedUsers       │ (userId)     │
└──────────────┘         └──────────────┘        └──────────────┘
```

---

## Network Protocol

```
HTTP/WebSocket Communication

1. Initial Connection
   Flutter App ──HTTP→ Node Server (handshake)
   Flutter App ←──OK─── Node Server
   
2. WebSocket Upgrade
   Flutter App ──UPGRADE→ Node Server
   Connection established (WebSocket)

3. Real-time Messages
   Flutter App ──event1 (JSON)──→ Server
   Flutter App ←──event2 (JSON)─── Server
   (Bidirectional, low latency)

4. Graceful Disconnect
   Flutter App ──disconnect→ Server
   Server cleans up socket connection
```

---

## Message Model Structure

```
Message JSON
{
  "id": "1234567890",           // Unique identifier
  "senderId": 1,                 // Sender's user ID
  "senderName": "Raj Kumar",     // Sender's name
  "recipientId": 2,              // Recipient's user ID
  "text": "Hello Priya!",        // Message content
  "timestamp": "2026-01-30T...", // When sent (ISO format)
  "isMe": false                  // Is receiver the sender?
}
```

---

## Error Handling Flow

```
Error Occurs
     │
     ▼
┌──────────────────────┐
│ Try-Catch Block      │
│ Captures Exception   │
└──────┬───────────────┘
       │
       ▼
┌──────────────────────┐
│ Determine Error Type │
│ - Network           │
│ - Validation        │
│ - Server            │
└──────┬───────────────┘
       │
       ├─→ Show Snackbar Message
       │   (User friendly error)
       │
       ├─→ Log to Console
       │   (Developer debugging)
       │
       └─→ Retry Option
           (If network error)
```

---

## Deployment Architecture (Future)

```
┌────────────────────────────────────────────────┐
│          Production Deployment                  │
└────────────────────────────────────────────────┘

┌─────────────────────────┐
│   Load Balancer         │
│   (Multiple Servers)    │
└────────────┬────────────┘
             │
    ┌────────┴────────┐
    │                 │
┌───▼────────┐  ┌────▼─────┐
│ Server 1   │  │ Server 2  │
│ Node.js    │  │ Node.js   │
│ Socket.IO  │  │ Socket.IO │
└───┬────────┘  └────┬──────┘
    │                │
    └────┬───────────┘
         │
    ┌────▼───────────┐
    │ MongoDB        │
    │ (Messages DB)  │
    │ (Users DB)     │
    └────────────────┘
```

---

**This architecture enables:**
- ✅ Real-time bidirectional communication
- ✅ Scalable to multiple users
- ✅ Responsive UI with GetX
- ✅ Clean separation of concerns
- ✅ Easy to test and maintain
- ✅ Production-ready structure

---
