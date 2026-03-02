# 🔧 Multi-Device Chat Setup Guide

## समस्या (Problem)
2 अलग-अलग devices पर chat करने के लिए IP address configuration की जरूरत है।

---

## ✅ किए गए Changes (Changes Made)

### 1. **Server Config फ़ाइल बनाई**
   - Location: `lib/config/server_config.dart`
   - यहाँ से आसानी से IP address change कर सकते हो

### 2. **Socket Service Updated**
   - अब `ServerConfig` से connection URL लेता है
   - Better reconnection strategy लगाया
   - WebSocket + Polling दोनों support करता है

---

## 📱 Multi-Device Chat के लिए Setup

### Step 1️⃣: अपना Machine IP Address खोजो

**macOS पर:**
```bash
ifconfig
```
Output में देखो `inet` वाली line (जैसे: `192.168.1.100` या `10.0.0.5`)

**Windows पर:**
```cmd
ipconfig
```
Output में देखो `IPv4 Address` (जैसे: `192.168.1.100`)

**Linux पर:**
```bash
hostname -I
```

### Step 2️⃣: Server Config को Update करो

फ़ाइल खोलो: [lib/config/server_config.dart](lib/config/server_config.dart#L14)

```dart
// पहले (Before)
static const String SERVER_IP = '192.168.1.100';

// अपना IP डालो (Replace with your IP)
static const String SERVER_IP = 'YOUR_MACHINE_IP_HERE';
```

**Example:**
```dart
static const String SERVER_IP = '192.168.1.105';
```

### Step 3️⃣: Server को Start करो

```bash
# Terminal में जाओ
cd my-server

# Server start करो
node index.js
```

Output में कुछ ऐसा दिखना चाहिए:
```
🚀 Server running on http://0.0.0.0:3000
📡 Socket.IO: ws://0.0.0.0:3000
```

### Step 4️⃣: दोनों Devices को एक ही Network पर जोड़ो

- सभी devices को **same WiFi** network से connect करो
- या same **Ethernet network** पर हो

### Step 5️⃣: Flutter App को दोनों Devices पर Run करो

```bash
flutter run
```

---

## 🧪 Test करने के लिए

1. **Device 1** पर app open करो
2. **Device 2** पर app open करो
3. एक device से दूसरे को message भेजो
4. Message दूसरे device पर आ जाना चाहिए ✅

---

## 🐛 अगर काम न हो (Troubleshooting)

### ❌ "Server से connected नही है" Error

**कारण:** IP address गलत है या server नहीं चल रहा

**समाधान:**
1. Server चल रहा है? → Terminal में check करो
2. IP address सही है? → `ifconfig` से फिर से check करो
3. Firewall अवरोध कर रहा है? → Firewall settings check करो

### ❌ Devices एक दूसरे को see नहीं कर रहे

**कारण:** Same network पर नहीं हैं

**समाधान:**
1. सभी devices को same WiFi से connect करो
2. Network का नाम और password दोबारा check करो

### ❌ Connection बार-बार break हो रहा है

**कारण:** WiFi unstable है या Reconnection settings की समस्या

**Update:** अब `socket_service.dart` में automatic reconnection लगाया है:
- 10 तक reconnection attempts करेगा
- हर बार 1-5 seconds का delay होगा

---

## 📝 Important Files

| File | Purpose |
|------|---------|
| [lib/config/server_config.dart](lib/config/server_config.dart) | IP Configuration |
| [lib/service/socket_service.dart](lib/service/socket_service.dart) | Socket Connection Logic |
| [my-server/index.js](my-server/index.js) | Backend Server |

---

## 🔒 Security Notes

- **Production के लिए:** HTTPS use करो, SSL certificate लगाओ
- **अभी के लिए:** Local network पर है, तो ठीक है

---

## 💡 Tips

- अपनी IP को comment में लिखा करो ताकि बाद में याद रहे
- Server को हमेशा running रखो chat करते समय
- Devices को same network से disconnect करो तो app gracefully handle करेगा

---

**✅ All set! अब 2 devices पर chat करना शुरू करो!**
