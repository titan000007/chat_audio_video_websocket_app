import 'package:hive/hive.dart';
import '../models/chat_model.dart';

class LocalStorageService {
  static const String messagesBoxName = 'chat_messages';

  // Initialize Hive
  static Future<void> init() async {
    // Register adapter for Message class
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MessageAdapter());
    }
    await Hive.openBox<Message>(messagesBoxName);
  }

  // Save message locally
  static Future<void> saveMessage(Message message) async {
    final box = Hive.box<Message>(messagesBoxName);
    await box.add(message);
    print('💾 Message saved locally: ${message.text}');
  }

  // Get all messages
  static Future<List<Message>> getAllMessages() async {
    final box = Hive.box<Message>(messagesBoxName);
    return box.values.toList();
  }

  // Clear all messages
  static Future<void> clearAllMessages() async {
    final box = Hive.box<Message>(messagesBoxName);
    await box.clear();
    print('🗑️ All messages cleared');
  }

  // Delete specific message
  static Future<void> deleteMessage(int index) async {
    final box = Hive.box<Message>(messagesBoxName);
    await box.deleteAt(index);
  }

  // Get message count
  static int getMessageCount() {
    final box = Hive.box<Message>(messagesBoxName);
    return box.length;
  }
}

// Adapter for Message class (for Hive serialization)
class MessageAdapter extends TypeAdapter<Message> {
  @override
  final int typeId = 0;

  @override
  Message read(BinaryReader reader) {
    final id = reader.readString();
    final text = reader.readString();
    final sender = reader.readString();
    final timestamp = DateTime.parse(reader.readString());
    final isMe = reader.readBool();

    return Message(
      id: id,
      text: text,
      sender: sender,
      timestamp: timestamp,
      isMe: isMe,
    );
  }

  @override
  void write(BinaryWriter writer, Message obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.text);
    writer.writeString(obj.sender);
    writer.writeString(obj.timestamp.toIso8601String());
    writer.writeBool(obj.isMe);
  }
}
