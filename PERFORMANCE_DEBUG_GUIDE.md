# 🚀 Performance Debugging Guide

## What's New (Performance Improvements)

Your chat app now has **real-time performance monitoring** built in! Here's how to use it:

---

## 🎯 Performance Metrics (Real-Time Overlay)

When you run the app, a **performance stats widget** appears in the **bottom-right corner** of the chat screen:

```
⚡ PERF 🟢
RTT: 45ms
Msgs: 12
Conn: 🟢
Health: 100%
```

### What Each Metric Means:

| Metric | Meaning | Good Range |
|--------|---------|------------|
| **RTT** | Round-Trip Time (network latency) | < 100ms |
| **Msgs** | Total messages in current chat | N/A |
| **Conn** | Connection status (🟢 online, 🔴 offline) | 🟢 |
| **Health** | Overall connection quality % | > 75% |

### Health Color Indicator:
- 🟢 **Green** (75-100%): Excellent
- 🟡 **Yellow** (50-74%): Good
- 🟠 **Orange** (25-49%): Fair
- 🔴 **Red** (0-24%): Poor

---

## 📊 Console Logging

The app also logs performance data to the console:

### Socket RTT Tracking
```
⏱️ Message RTT: 52 ms | Avg: 48.50 ms
```

### Message Events
```
📤 Message sent successfully: Your message here
📩 New message received: {"text": "..."}
```

---

## 🛠️ Programmatic Access

### In Your ChatController:

```dart
// Get average RTT
double rttMs = controller.averageRTT.value;
print('Average latency: ${rttMs.toStringAsFixed(2)} ms');

// Check connection health (0-100%)
int health = controller.getConnectionHealth();
print('Connection health: $health%');

// Get total messages received
int msgCount = controller.totalMessagesReceived.value;
print('Total messages: $msgCount');

// Print all metrics to console
controller.printPerformanceStats();

// Get formatted metrics string
String metricsString = controller.getPerformanceMetrics();
print(metricsString);
```

---

## 🔍 Debugging Tips

### 1. **Check Network Latency**
- If RTT > 500ms, your network is slow or server is far away
- Test server responsiveness: 
  ```bash
  curl -w '@curl-format.txt' http://localhost:3000/
  ```

### 2. **Monitor Message Processing**
- Watch the "Msgs" counter in the overlay
- If it doesn't increase, check server connectivity

### 3. **Connection Issues**
- Look for 🔴 in the Conn indicator
- Check console logs for `connect_error` events

### 4. **Performance Bottlenecks**
The overlay shows if your:
- **Network is slow** (High RTT)
- **Server is unresponsive** (Health < 50%)
- **Connection is unstable** (Conn = 🔴)

---

## 📦 Performance Monitoring Features

### Real-Time Data Tracking:
✅ **RTT Calculation**: Tracks send/receive timestamps automatically  
✅ **Health Scoring**: Calculates connection quality  
✅ **Message Counters**: Counts total messages received  
✅ **Live Overlay**: Shows metrics while chatting  
✅ **Console Logging**: Detailed timing info in DevTools  

---

## 🎮 How to Use During Development

### 1. **Enable Performance Overlay** (Already enabled!)
The overlay is visible by default. To disable it later:

In [chat_screen.dart](lib/chat/chats/view/chat_screen.dart), remove or comment out:
```dart
// PerformanceStatsWidget(controller: controller),
```

### 2. **Test Network Conditions**
- Use Chrome DevTools Network throttling
- Or run server with `--delay 100` to simulate latency

### 3. **Analyze RTT Trends**
- Send multiple messages
- Watch average RTT stabilize
- Compare against baseline

---

## 📝 What Was Changed

1. **socket_service.dart**
   - Added RTT tracking with timestamp markers
   - Added performance metrics (averageRTT, totalMessagesReceived)
   - Calculate RTT on every message receipt

2. **chat_controller.dart**
   - Added getter for RTT and message counters
   - Added `getConnectionHealth()` method
   - Added `getPerformanceMetrics()` and `printPerformanceStats()`

3. **chat_screen.dart**
   - Integrated `PerformanceStatsWidget` overlay
   - Displays metrics in bottom-right corner

4. **performance_overlay.dart** (New)
   - Real-time visual indicator of performance
   - Color-coded health status
   - Shows all key metrics at a glance

---

## 🚀 Next Steps (Optional Optimizations)

Once you identify bottlenecks:

1. **High RTT?** → Check server proximity, network quality
2. **Slow UI?** → Profile with DevTools Timeline
3. **Many rebuilds?** → Use Obx wisely, optimize widgets
4. **Memory leaks?** → Check StreamSubscriptions, dispose properly

---

## 🔧 For Production

**Remember to remove or disable the overlay before shipping!**

Comment out in [chat_screen.dart](lib/chat/chats/view/chat_screen.dart):
```dart
// PerformanceStatsWidget(controller: controller),
```

Or set an environment flag:
```dart
if (kDebugMode) {
  PerformanceStatsWidget(controller: controller),
}
```

---

**Happy debugging! 🎉**
