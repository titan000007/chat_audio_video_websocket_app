# ⚡ Quick Reference Guide

## 🚀 Start Chat App in 30 Seconds

### Terminal 1: Start Backend
```bash
cd /Users/titan7/Desktop/MyWorkspace/DemoApps/Demo_practice/my-server
PORT=3001 node index.js
```

### Terminal 2: Run Flutter
```bash
cd /Users/titan7/Desktop/MyWorkspace/DemoApps/Demo_practice
flutter run
```

**Done! App is running! 🎉**

---

## 📱 How to Test Two-User Chat

### Device 1:
```
1. Type: "Raj Kumar"
2. Click: Continue →
3. Click: "Priya Singh"
4. Type message: "Hello!"
5. Send
```

### Device 2:
```
1. Type: "Priya Singh"
2. Click: Continue →
3. Click: "Raj Kumar"
4. Wait for message
5. Reply: "Hi there!"
```

**Messages sync instantly! ✅**

---

## 🔧 Common Commands

| Command | Purpose |
|---------|---------|
| `PORT=3001 node index.js` | Start backend server |
| `flutter run` | Run Flutter app |
| `flutter run -d <device_id>` | Run on specific device |
| `flutter clean` | Clean build artifacts |
| `pub get` | Install dependencies |
| `npm install` | Install Node packages |

---

## 🐛 Fix Common Issues

### Issue: Port 3001 Already In Use
```bash
# Use different port
PORT=3002 node index.js
# Update socket_service.dart to use 3002
```

### Issue: Can't Connect
```bash
# Check if server is running
curl http://localhost:3001/api/health

# Check if port is open
lsof -i :3001
```

### Issue: Android Emulator
```bash
# Use special IP for emulator
http://10.0.2.2:3001  (instead of localhost)
```

---

## 📊 API Endpoints Quick List

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/health` | GET | Check server status |
| `/api/users` | GET | Get all users |
| `/api/users/:id` | GET | Get user by ID |
| `/api/messages` | GET | Get all messages |
| `/api/chats` | GET | Get chat list |
| `/api/online-users` | GET | Get online users |

---

## 🎯 Socket.IO Events Quick Ref

### Send (Client → Server)
```dart
socket.emit('user_join', {'userId': 1, 'userName': 'Raj'});
socket.emit('send_message', {
  'senderId': 1,
  'senderName': 'Raj',
  'recipientId': 2,
  'text': 'Hello!'
});
socket.emit('typing', {'recipientId': 2});
socket.emit('stop_typing', {'recipientId': 2});
```

### Listen (Server → Client)
```dart
socket.on('receive_message', (data) { /* ... */ });
socket.on('user_online', (data) { /* ... */ });
socket.on('user_offline', (data) { /* ... */ });
socket.on('user_typing', (data) { /* ... */ });
socket.on('online_users', (data) { /* ... */ });
```

---

## 💡 Code Snippets

### Send Message
```dart
void sendMessage() {
  final text = messageController.text.trim();
  if (text.isEmpty) return;
  
  _socketService.sendMessage(text);
  messageController.clear();
}
```

### Listen to Messages
```dart
socket.on('receive_message', (data) {
  final message = Message.fromJson(data);
  messages.add(message);
});
```

### Set User Info
```dart
_socketService.setUserInfo(1, 'Raj Kumar');
_socketService.setRecipient(2, 'Priya Singh');
```

---

## 📝 Demo Users

| User | ID | Password | Email |
|------|----|----|-------|
| Raj Kumar | 1 | - | raj@example.com |
| Priya Singh | 2 | - | priya@example.com |
| Amit Patel | 3 | - | amit@example.com |
| Neha Verma | 4 | - | neha@example.com |

---

## 🎨 UI Components

| Screen | Purpose |
|--------|---------|
| WelcomeScreen | User name entry |
| UserSelectionScreen | Choose recipient |
| ChatScreen | Send/receive messages |

---

## 📂 File Locations

| File | Path |
|------|------|
| Server | `my-server/index.js` |
| Socket Service | `lib/chat/chats/service/socket_service.dart` |
| Chat Controller | `lib/chat/chats/controllers/chat_controller.dart` |
| Chat Screen | `lib/chat/chats/view/chat_screen.dart` |
| Message Model | `lib/chat/chats/models/chat_model.dart` |

---

## 🔌 Connection Flow

```
App Start
  ↓
Initialize SocketService
  ↓
Connect to ws://localhost:3001
  ↓
Show WelcomeScreen
  ↓
User enters name
  ↓
Show UserSelectionScreen
  ↓
User selects recipient
  ↓
Show ChatScreen
  ↓
User types & sends message
  ↓
Emit to server
  ↓
Server finds recipient
  ↓
Emit to recipient app
  ↓
Message appears! ✅
```

---

## ⚙️ Configuration

### Server Config
```javascript
// In index.js
const PORT = process.env.PORT || 3000;
const CORS_ORIGIN = '*';  // Allow all origins
```

### Socket Config
```dart
// In socket_service.dart
final socket = IO.io(
  'http://localhost:3001',
  IO.OptionBuilder()
    .setTransports(['websocket'])
    .enableAutoConnect()
    .enableReconnection()
    .build(),
);
```

---

## 📈 Performance Tips

1. **Use `.obs`** - Makes variables reactive
2. **Use `Obx()`** - Only rebuild when data changes
3. **Use `GetView`** - Auto inject controller
4. **Clear messages** - Reduce memory usage
5. **Close connections** - Proper cleanup in `onClose()`

---

## 🚀 Deployment Checklist

- [ ] Update server URL for production
- [ ] Enable HTTPS/WSS instead of HTTP/WS
- [ ] Add environment variables for configuration
- [ ] Add database for message persistence
- [ ] Add user authentication
- [ ] Set up CORS for specific domains
- [ ] Add error logging service
- [ ] Set up monitoring/alerts
- [ ] Add rate limiting
- [ ] Test with multiple concurrent users

---

## 📞 Quick Fixes

```bash
# Clear Flutter cache
flutter clean && flutter pub get

# Kill process on port 3001
lsof -i :3001 | grep LISTEN | awk '{print $2}' | xargs kill -9

# Reinstall Node modules
cd my-server && rm -rf node_modules && npm install

# Check server logs
tail -f server.log
```

---

## ✅ Pre-Flight Checklist

- [ ] Node.js installed
- [ ] Flutter SDK installed
- [ ] Port 3001 available
- [ ] Internet connection working
- [ ] Git clone completed
- [ ] Dependencies installed
- [ ] Server starts without errors
- [ ] Flutter app runs without errors

---

## 🎯 Testing Commands

```bash
# Test server health
curl http://localhost:3001/api/health

# Get all users
curl http://localhost:3001/api/users

# Get online users
curl http://localhost:3001/api/online-users

# Get all messages
curl http://localhost:3001/api/messages
```

---

## 🆘 Support Resources

- **Documentation**: `SETUP_GUIDE.md`, `TESTING_GUIDE.md`
- **Architecture**: `ARCHITECTURE.md`
- **Implementation**: `IMPLEMENTATION_COMPLETE.md`
- **API Docs**: `my-server/README_SOCKET_IO.md`

---

**Ready to chat! 💬🚀**

For detailed info, see the main documentation files.
