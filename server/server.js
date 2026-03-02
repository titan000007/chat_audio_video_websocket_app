const express = require('express');
const app = express();
const http = require('http').createServer(app);
const io = require('socket.io')(http, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

app.use(express.json());

// Store active users with their FCM tokens
const activeUsers = new Map();

app.get('/', (req, res) => {
  res.send('Chat Server is running!');
});

io.on('connection', (socket) => {
  console.log('✅ User connected:', socket.id);

  // User joins with name and FCM token
  socket.on('user_join', (data) => {
  console.log('📥 ========== USER JOIN ==========');
  console.log('📦 Received data:', JSON.stringify(data, null, 2));
  
  const { userId, userName, fcmToken } = data;
  
  // Validate data
  if (!userId || !userName) {
    console.log('⚠️ Invalid user data - missing userId or userName');
    return;
  }
  
  // Check if user already exists
  if (activeUsers.has(userId)) {
    console.log(`⚠️ User ${userId} already exists, updating...`);
  }
  
  // Store user
  activeUsers.set(userId, {
    socketId: socket.id,
    userName: userName,
    fcmToken: fcmToken,
    userId: userId,
    isOnline: true
  });

  socket.userId = userId;
  socket.userName = userName;

  console.log(`✅ ${userName} joined successfully`);
  console.log(`📊 Socket ID: ${socket.id}`);
  console.log(`📊 User ID: ${userId}`);
  console.log(`📊 Total users in map: ${activeUsers.size}`);
  
  // Log all users
  console.log('📋 All active users:');
  activeUsers.forEach((user, id) => {
    console.log(`   - ${user.userName} (ID: ${id}, Socket: ${user.socketId})`);
  });
  
  // Send updated user list to all clients
  const onlineUsers = Array.from(activeUsers.values()).filter(user => user.isOnline);
  
  console.log(`📤 Broadcasting ${onlineUsers.length} users to all clients`);
  
  io.emit('users_update', onlineUsers);
  console.log('====================================');
});

  // Regular text message
  socket.on('send_message', (data) => {
    const { recipientId, text, senderName } = data;
    
    console.log(`📨 Message from ${senderName} to ${recipientId}: ${text}`);

    const recipient = activeUsers.get(recipientId);
    
    if (recipient && recipient.isOnline) {
      // Send to specific recipient
      io.to(recipient.socketId).emit('receive_message', {
        id: Date.now().toString(),
        text: text,
        senderName: senderName,
        senderId: socket.userId,
        timestamp: new Date().toISOString()
      });
    } else {
      console.log(`⚠️ Recipient ${recipientId} is offline or not found`);
    }
  });

  // WebRTC Signaling: Initiate Call
  socket.on('call_initiate', (data) => {
    const { recipientId, callType, offer, callerName } = data;
    
    console.log(`📞 ${callType} call from ${callerName} to ${recipientId}`);

    const recipient = activeUsers.get(recipientId);
    
    if (recipient && recipient.isOnline) {
      io.to(recipient.socketId).emit('incoming_call', {
        callerId: socket.userId,
        callerName: callerName,
        callType: callType,
        offer: offer
      });
    } else {
      socket.emit('call_failed', {
        reason: 'User is offline'
      });
    }
  });

  // WebRTC: Answer Call
  socket.on('call_answer', (data) => {
    const { callerId, answer } = data;
    
    const caller = activeUsers.get(callerId);
    
    if (caller && caller.isOnline) {
      io.to(caller.socketId).emit('call_answered', {
        answer: answer,
        answererId: socket.userId
      });
    }
  });

  // WebRTC: ICE Candidate
  socket.on('ice_candidate', (data) => {
    const { recipientId, candidate } = data;
    
    const recipient = activeUsers.get(recipientId);
    
    if (recipient && recipient.isOnline) {
      io.to(recipient.socketId).emit('ice_candidate', {
        candidate: candidate,
        senderId: socket.userId
      });
    }
  });

  // End Call
  socket.on('call_end', (data) => {
    const { recipientId } = data;
    
    const recipient = activeUsers.get(recipientId);
    
    if (recipient && recipient.isOnline) {
      io.to(recipient.socketId).emit('call_ended', {
        endedBy: socket.userId
      });
    }
  });

  // Reject Call
  socket.on('call_reject', (data) => {
    const { callerId } = data;
    
    const caller = activeUsers.get(callerId);
    
    if (caller && caller.isOnline) {
      io.to(caller.socketId).emit('call_rejected', {
        rejectedBy: socket.userId
      });
    }
  });

  // User disconnects
  // User disconnects
socket.on('disconnect', () => {
  console.log('📵 ========== USER DISCONNECT ==========');
  console.log('❌ Socket disconnected:', socket.id);

  if (socket.userId) {
    const userName = socket.userName || 'Unknown';
    
    // REMOVE user completely instead of marking offline
    activeUsers.delete(socket.userId);
    
    console.log(`✅ Removed ${userName} (ID: ${socket.userId})`);
    console.log(`📊 Remaining users: ${activeUsers.size}`);
    
    // Notify all users with updated list (only online users)
    const onlineUsers = Array.from(activeUsers.values());
    
    console.log(`📤 Broadcasting updated user list:`);
    console.log(`   - Total users: ${onlineUsers.length}`);
    console.log(`   - Users:`, onlineUsers.map(u => `${u.userName}(${u.userId})`));
    
    io.emit('users_update', onlineUsers);
    console.log('✅ Broadcast complete');
  }
  console.log('========================================');
});
});

const PORT = process.env.PORT || 3000;
http.listen(PORT, '0.0.0.0', () => {
  console.log(`🚀 Server running on port ${PORT}`);
});