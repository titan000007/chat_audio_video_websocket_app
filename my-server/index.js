const express = require('express');
const fs = require('fs');
const path = require('path');
const http = require('http');
const socketIo = require('socket.io');

const app = express();
const server = http.createServer(app);
const io = socketIo(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// Middleware
app.use(express.json());
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE');
  next();
});

// Load demo data
const demoData = JSON.parse(fs.readFileSync(path.join(__dirname, 'demo-data.json'), 'utf8'));

// Store connected users
const connectedUsers = new Map();

// REST API Routes
app.get('/api/users', (req, res) => {
  res.json(demoData.users);
});

app.get('/api/users/:id', (req, res) => {
  const user = demoData.users.find(u => u.id === parseInt(req.params.id));
  if (!user) {
    return res.status(404).json({ message: 'User not found' });
  }
  res.json(user);
});

app.get('/api/messages', (req, res) => {
  res.json(demoData.messages);
});

app.post('/api/messages', (req, res) => {
  const { userId, text, timestamp } = req.body;
  
  if (!userId || !text) {
    return res.status(400).json({ message: 'userId and text are required' });
  }

  const newMessage = {
    id: demoData.messages.length + 1,
    userId,
    text,
    timestamp: timestamp || new Date().toISOString()
  };
  
  demoData.messages.push(newMessage);
  res.status(201).json(newMessage);
});

app.get('/api/chats', (req, res) => {
  res.json(demoData.chats);
});

app.get('/api/online-users', (req, res) => {
  const onlineUsers = Array.from(connectedUsers.values());
  res.json(onlineUsers);
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'Server is running', timestamp: new Date().toISOString() });
});

// Socket.IO Real-time Chat
io.on('connection', (socket) => {
  console.log(`\n🔗 New connection: ${socket.id}`);

  // User join event
  socket.on('user_join', (data) => {
    const { userId, userName } = data;
    connectedUsers.set(socket.id, {
      socketId: socket.id,
      userId,
      userName
    });

    console.log(`✅ User joined: ${userName} (${userId})`);
    
    // Broadcast that user is online
    io.emit('user_online', {
      userId,
      userName,
      status: 'online'
    });

    // Send all online users to this client
    socket.emit('online_users', Array.from(connectedUsers.values()));
  });

  // Message send event
  socket.on('send_message', (data) => {
    const { senderId, senderName, recipientId, text } = data;
    
    const message = {
      id: Date.now().toString(),
      senderId,
      senderName,
      recipientId,
      text,
      timestamp: new Date().toISOString(),
      isMe: false
    };

    console.log(`💬 Message from ${senderName} (${senderId}) to user ${recipientId}: ${text}`);

    // Find and send to recipient
    let recipientFound = false;
    for (let [key, user] of connectedUsers) {
      if (user.userId === recipientId) {
        io.to(key).emit('receive_message', message);
        recipientFound = true;
        console.log(`✅ Message delivered to ${user.userName}`);
        break;
      }
    }
    
    if (!recipientFound) {
      console.log(`⚠️ Recipient (${recipientId}) not found in connected users`);
    }
  });

  // Typing indicator
  socket.on('typing', (data) => {
    const { recipientId, senderName } = data;
    
    for (let [key, user] of connectedUsers) {
      if (user.userId === recipientId) {
        io.to(key).emit('user_typing', {
          senderName,
          isTyping: true
        });
        break;
      }
    }
  });

  // Stop typing
  socket.on('stop_typing', (data) => {
    const { recipientId, senderName } = data;
    
    for (let [key, user] of connectedUsers) {
      if (user.userId === recipientId) {
        io.to(key).emit('user_typing', {
          senderName,
          isTyping: false
        });
        break;
      }
    }
  });

  // Disconnect event
  socket.on('disconnect', () => {
    const user = connectedUsers.get(socket.id);
    if (user) {
      connectedUsers.delete(socket.id);
      console.log(`❌ User disconnected: ${user.userName}`);
      
      io.emit('user_offline', {
        userId: user.userId,
        userName: user.userName,
        status: 'offline'
      });
    }
  });

  socket.on('error', (error) => {
    console.error(`⚠️ Socket Error: ${error}`);
  });
});

const PORT = process.env.PORT || 3000;

server.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🚀 Server running on http://0.0.0.0:${PORT}`);
  console.log(`📡 Socket.IO: ws://0.0.0.0:${PORT}`);
  console.log(`📊 Health check: http://0.0.0.0:${PORT}/api/health\n`);
});


