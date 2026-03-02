# 🚀 Chat App - Socket.IO Backend

## Setup Instructions

### 1. Install Dependencies
```bash
cd my-server
npm install
```

### 2. Start the Server
```bash
npm start
```

Server will run on: **http://localhost:3000**

### 3. Socket.IO Connection Details

The Flutter app connects to:
- **URL**: `http://localhost:3000`
- **Transport**: WebSocket
- **Reconnection**: Enabled (1 second delay)

## 📡 Socket.IO Events

### Client → Server Events

1. **user_join** - User joins the chat
   ```json
   {
     "userId": 1,
     "userName": "Raj Kumar"
   }
   ```

2. **send_message** - Send message to recipient
   ```json
   {
     "senderId": 1,
     "senderName": "Raj Kumar",
     "recipientId": 2,
     "text": "Hello!",
     "timestamp": "2026-01-30T10:30:00Z"
   }
   ```

3. **typing** - User started typing
   ```json
   {
     "senderName": "Raj Kumar",
     "recipientId": 2
   }
   ```

4. **stop_typing** - User stopped typing
   ```json
   {
     "senderName": "Raj Kumar",
     "recipientId": 2
   }
   ```

### Server → Client Events

1. **receive_message** - New message received
   ```json
   {
     "id": "1234567890",
     "senderId": 1,
     "senderName": "Raj Kumar",
     "recipientId": 2,
     "text": "Hello!",
     "timestamp": "2026-01-30T10:30:00Z"
   }
   ```

2. **user_online** - User came online
   ```json
   {
     "userId": 1,
     "userName": "Raj Kumar",
     "status": "online"
   }
   ```

3. **user_offline** - User went offline
   ```json
   {
     "userId": 1,
     "userName": "Raj Kumar",
     "status": "offline"
   }
   ```

4. **online_users** - List of online users
   ```json
   [
     {
       "socketId": "...",
       "userId": 1,
       "userName": "Raj Kumar"
     },
     {
       "socketId": "...",
       "userId": 2,
       "userName": "Priya Singh"
     }
   ]
   ```

5. **user_typing** - User is typing
   ```json
   {
     "senderName": "Raj Kumar",
     "isTyping": true
   }
   ```

## 🔌 REST API Endpoints

- `GET /api/health` - Server health check
- `GET /api/users` - Get all users
- `GET /api/users/:id` - Get specific user
- `GET /api/messages` - Get all messages
- `GET /api/chats` - Get all chats
- `GET /api/online-users` - Get currently online users
- `POST /api/messages` - Save a message

## 📝 Demo Data

The `demo-data.json` file contains sample users:
- Raj Kumar (ID: 1)
- Priya Singh (ID: 2)
- Amit Patel (ID: 3)
- Neha Verma (ID: 4)

## 🐛 Troubleshooting

### Flutter app can't connect to server
- Make sure server is running on `http://localhost:3000`
- Check if `socket_io_client` package is installed
- For Android emulator, use: `http://10.0.2.2:3000`

### Messages not being received
- Check console logs on both server and Flutter app
- Make sure WebSocket connection is established
- Verify recipient ID is correct

### CORS Issues
- CORS is enabled for all origins (`*`)
- For production, specify allowed origins in `cors` options

## 📦 File Structure

```
my-server/
├── index.js              # Main server file
├── demo-data.json        # Sample data
├── package.json          # Dependencies
└── node_modules/         # Installed packages
```

## 🎯 How Two-User Chat Works

1. **User A** enters name and selects recipient (User B)
2. **Server** receives `user_join` event from User A
3. **User A** sees list of online users
4. **User A** selects User B to start chatting
5. **User A** sends message via `send_message` event
6. **Server** finds User B's socket connection
7. **Server** emits `receive_message` to User B
8. **User B** receives message in real-time
9. **User B** can reply, and cycle repeats

## 🚀 For Production

1. Deploy to a cloud server (Heroku, AWS, etc.)
2. Update Flutter app URL to production server
3. Enable CORS for specific origins
4. Use HTTPS instead of HTTP
5. Implement authentication
6. Add message persistence (database)
7. Add user authentication

---

**Happy Chatting! 💬**
