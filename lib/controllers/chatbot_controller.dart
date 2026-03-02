import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class ChatbotController extends GetxController {
  final TextEditingController textController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // Messages list: {role: 'user' | 'assistant', content: 'text'}
  final messages = <Map<String, String>>[].obs;
  final isLoading = false.obs;

  // Store conversation history for better context
  final conversationHistory = <Map<String, String>>[];

  @override
  void onInit() {
    super.onInit();
    // Initial greeting
    messages.add({
      'role': 'assistant',
      'content':
          'Hello! Main aapka AI Assistant hu. Main aapki kya madad kar sakta hu?',
    });
  }

  Future<void> sendMessage() async {
    final text = textController.text.trim();
    if (text.isEmpty) return;

    textController.clear();
    messages.add({'role': 'user', 'content': text});
    conversationHistory.add({'role': 'user', 'content': text});
    _scrollToBottom();
    isLoading.value = true;

    try {
      String? response;

      // Try multiple APIs with fallback
      response = await _sendToHuggingFaceBlenderbot(text);

      if (response == null || response.isEmpty) {
        response = await _sendToHuggingFaceGPT2(text);
      }

      if (response == null || response.isEmpty) {
        response = await _sendToOpenAICompatible(text);
      }

      if (response != null && response.isNotEmpty) {
        messages.add({'role': 'assistant', 'content': response});
        conversationHistory.add({'role': 'assistant', 'content': response});
      } else {
        messages.add({
          'role': 'assistant',
          'content':
              'Maaf kijiye, main abhi jawab nahi de pa raha. Kripya dobara koshish karein.',
        });
      }
    } catch (e) {
      print('Error in sendMessage: $e');
      messages.add({
        'role': 'assistant',
        'content':
            'Connection error ho gaya. Internet check karein aur phir try karein.',
      });
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  // BEST OPTION: Hugging Face Blenderbot (Works great for conversations)
  Future<String?> _sendToHuggingFaceBlenderbot(String text) async {
    try {
      print('Trying Blenderbot API...');

      final response = await http
          .post(
            Uri.parse(
              'https://api-inference.huggingface.co/models/facebook/blenderbot-400M-distill',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "inputs": text,
              "parameters": {
                "max_length": 150,
                "min_length": 20,
                "temperature": 0.8,
                "top_p": 0.9,
              },
              "options": {"wait_for_model": true},
            }),
          )
          .timeout(const Duration(seconds: 30));

      print('Blenderbot Status: ${response.statusCode}');
      print('Blenderbot Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List && data.isNotEmpty) {
          final generatedText = data[0]['generated_text']?.toString().trim();
          if (generatedText != null && generatedText.isNotEmpty) {
            return generatedText;
          }
        } else if (data is Map && data.containsKey('generated_text')) {
          return data['generated_text']?.toString().trim();
        }
      } else if (response.statusCode == 503) {
        print('Model is loading, waiting...');
        await Future.delayed(const Duration(seconds: 3));
        return _sendToHuggingFaceBlenderbot(text); // Retry once
      }
    } catch (e) {
      print('Blenderbot Error: $e');
    }
    return null;
  }

  // BACKUP OPTION 1: DialoGPT
  Future<String?> _sendToHuggingFaceGPT2(String text) async {
    try {
      print('Trying DialoGPT API...');

      final response = await http
          .post(
            Uri.parse(
              'https://api-inference.huggingface.co/models/microsoft/DialoGPT-medium',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "inputs": text,
              "parameters": {"max_length": 100, "temperature": 0.7},
              "options": {"wait_for_model": true},
            }),
          )
          .timeout(const Duration(seconds: 30));

      print('DialoGPT Status: ${response.statusCode}');
      print('DialoGPT Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List && data.isNotEmpty) {
          final generatedText = data[0]['generated_text']?.toString().trim();
          if (generatedText != null && generatedText.isNotEmpty) {
            // Remove the input text if it's repeated in response
            return generatedText.replaceFirst(text, '').trim();
          }
        }
      }
    } catch (e) {
      print('DialoGPT Error: $e');
    }
    return null;
  }

  // BACKUP OPTION 2: Free OpenAI-compatible API
  Future<String?> _sendToOpenAICompatible(String text) async {
    try {
      print('Trying OpenAI-compatible API...');

      final response = await http
          .post(
            Uri.parse('https://api.deepinfra.com/v1/openai/chat/completions'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              "model": "meta-llama/Meta-Llama-3-8B-Instruct",
              "messages": [
                {
                  "role": "system",
                  "content":
                      "You are a helpful AI assistant. Respond in a friendly and conversational manner. Keep responses concise.",
                },
                ...conversationHistory.take(10), // Last 10 messages for context
              ],
              "max_tokens": 200,
              "temperature": 0.7,
            }),
          )
          .timeout(const Duration(seconds: 30));

      print('OpenAI-compatible Status: ${response.statusCode}');
      print('OpenAI-compatible Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices']?[0]?['message']?['content'];

        if (content != null && content.toString().trim().isNotEmpty) {
          return content.toString().trim();
        }
      }
    } catch (e) {
      print('OpenAI-compatible Error: $e');
    }
    return null;
  }

  // PREMIUM OPTION: Groq (Fast & Reliable - Requires Free API Key)
  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void onClose() {
    textController.dispose();
    scrollController.dispose();
    super.onClose();
  }
}
