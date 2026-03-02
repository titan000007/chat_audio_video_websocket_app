# 🧪 Testing & Examples

## 📱 Testing the Chat App

### Test Case 1: Single User Registration
```
1. Open Flutter app
2. Enter name: "Raj Kumar"
3. Click "Continue →"
4. Should see user selection screen with available users
```

### Test Case 2: Two Users Chatting
```
Device 1 (User A - Raj Kumar):
1. Register as "Raj Kumar"
2. Select "Priya Singh" from list
3. Type message: "Hello Priya!"
4. Click Send
5. Message appears on screen with timestamp

Device 2 (User B - Priya Singh):
1. Register as "Priya Singh"
2. Select "Raj Kumar" from list
3. Should see message from Raj: "Hello Priya!"
4. Type reply: "Hi Raj! How are you?"
5. Click Send
6. Both users see the message thread
```

### Test Case 3: Connection Status
```
1. Start with server running (Online ✓)
2. Stop server → See "Offline ✗"
3. Restart server → See "Online ✓" (auto-reconnect)
4. Try sending → Error if offline
```

### Test Case 4: Typing Indicator
```
Device 1: Start typing message
Device 2: Should see "User is typing..." (if implemented)
Device 1: Finish typing and send
Device 2: Message appears with sender name and time
```

---

## 📡 Socket.IO Event Examples

### Server-side Events (index.js)

```javascript
// When user joins
io.emit('user_online', {
  userId: 1,
  userName: 'Raj Kumar',
  status: 'online'
});

// When message is sent
io.to(recipientSocketId).emit('receive_message', {
  id: '12345',
  senderId: 1,
  senderName: 'Raj Kumar',
  recipientId: 2,
  text: 'Hello!',
  timestamp: '2026-01-30T10:30:00Z'
});

// When user is typing
io.to(recipientSocketId).emit('user_typing', {
  senderName: 'Raj Kumar',
  isTyping: true
});
```

### Client-side Events (Flutter)

```dart
// Socket.IO service listening for events
socket.on('receive_message', (data) {
  final message = Message.fromJson(data);
  messages.add(message);
  print('📩 New message: ${message.text}');
});

socket.on('user_online', (data) {
  print('🟢 ${data['userName']} came online');
});

socket.on('user_typing', (data) {
  print('⌨️ ${data['senderName']} is typing...');
});
```

---

## 🧪 Manual Testing with cURL

### Test 1: Check Server Health
```bash
curl http://localhost:3001/api/health
```

**Response:**
```json
{
  "status": "Server is running",
  "timestamp": "2026-01-30T10:30:00.000Z"
}
```

### Test 2: Get All Users
```bash
curl http://localhost:3001/api/users
```

**Response:**
```json
[
  {
    "id": 1,
    "name": "Raj Kumar",
    "email": "raj@example.com",
    "avatar": "https://i.pravatar.cc/150?img=1",
    "status": "online"
  },
  {
    "id": 2,
    "name": "Priya Singh",
    "email": "priya@example.com",
    "avatar": "https://i.pravatar.cc/150?img=2",
    "status": "online"
  }
  // ... more users
]
```

### Test 3: Get Specific User
```bash
curl http://localhost:3001/api/users/1
```

**Response:**
```json
{
  "id": 1,
  "name": "Raj Kumar",
  "email": "raj@example.com",
  "avatar": "https://i.pravatar.cc/150?img=1",
  "status": "online"
}
```

### Test 4: Get Online Users
```bash
curl http://localhost:3001/api/online-users
```

**Response:**
```json
[
  {
    "socketId": "abc123xyz",
    "userId": 1,
    "userName": "Raj Kumar"
  },
  {
    "socketId": "def456uvw",
    "userId": 2,
    "userName": "Priya Singh"
  }
]
```

---

## 🔍 Debugging Console Output

### Server Console (Should show)
```
🚀 Server running on http://localhost:3001
📡 Socket.IO: ws://localhost:3001
📊 Health check: http://localhost:3001/api/health

🔗 New connection: abc123xyz
✅ User joined: Raj Kumar (1)
💬 Message from Raj Kumar to user 2: Hello!
⌨️ Raj Kumar is typing...
❌ User disconnected: Raj Kumar
```

### Flutter Console (Should show)
```
💡 ChatController initialized
✅ ChatController ready
✅ Socket connected!
👤 User info set: Raj Kumar (1)
💬 Recipient set: Priya Singh (2)
📤 Message sent: Hello!
📩 New message received: {id: ..., text: ..., sender: ...}
🔄 Fetching updated online users...
```

---

## ✅ Success Checklist

Before considering the app "ready":

- [ ] Server starts without errors
- [ ] Can register with a name
- [ ] Can see list of other users
- [ ] Can select a user to chat
- [ ] Can send a message
- [ ] Message appears on sender's screen
- [ ] Message appears on recipient's screen
- [ ] Connection status shows correctly
- [ ] Can send multiple messages
- [ ] Typing indicator works
- [ ] Can switch between users
- [ ] App handles disconnection gracefully
- [ ] No console errors
- [ ] UI is responsive

---

## 🎯 Performance Notes

- Socket.IO automatically handles reconnection
- Messages are real-time (no polling)
- UI updates reactively with GetX
- No database overhead (demo mode)
- Suitable for development and testing

---

## 📊 Data Flow Diagram

```
┌──────────────────────────────────────────────────────────┐
│                 Complete Data Flow                        │
└──────────────────────────────────────────────────────────┘

App Launch
    ↓
Welcome Screen (Name Entry)
    ↓
Create ChatController & SocketService
    ↓
Connect to Socket.IO Server (ws://localhost:3001)
    ↓
Server: Receive user_join event
    ↓
Show User Selection Screen
    ↓
Select Recipient (e.g., Priya Singh)
    ↓
Navigate to Chat Screen
    ↓
Type Message
    ↓
Send Button Click
    ↓
Emit send_message event to server
    ↓
Server: Find recipient's socket connection
    ↓
Server: Emit receive_message to recipient
    ↓
Both devices: Message appears in real-time
    ↓
Success! 🎉
```

---

## 🚀 Quick Start Commands

```bash
# Terminal 1: Start Server
cd /Users/titan7/Desktop/MyWorkspace/DemoApps/Demo_practice/my-server
PORT=3001 node index.js

# Terminal 2: Run Flutter App
cd /Users/titan7/Desktop/MyWorkspace/DemoApps/Demo_practice
flutter run

# Optional - Test with cURL
curl http://localhost:3001/api/health
```

---

## 💡 Tips & Tricks

1. **Quick Testing**: Use two browser tabs with web version
2. **Debug Messages**: Check "Console" in VS Code
3. **Network Logs**: Use Dart DevTools to see Socket events
4. **Port Issues**: If 3001 is used, try 3002 or 3003
5. **Reset Messages**: Click "Delete" button in app
6. **Change User**: Go back from Chat and select new user

---

**Happy Testing! 🧪**
