import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/brand_theme.dart';

final backendServiceProvider = Provider((ref) => BackendService());

class BackendService {
  // Bridge URL (Using IP to avoid hostname lookup issues in simulator)
  static const String _baseUrl = 'http://127.0.0.1:3000/api'; 
  
  // Owncast HLS Stream URL (Default to a public test stream)
  static const String owncastStreamUrl = 'https://devstreaming-cdn.apple.com/videos/streaming/examples/img_bipbop_adv_example_fmp4/master.m3u8';
  
  // ntfy Server URL
  static const String ntfyUrl = 'http://127.0.0.1:8081/poddium_alerts';

  Future<List<dynamic>> getInteractiveBoardContent(String poddiumId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/board/$poddiumId'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Error fetching board content: $e');
    }
    return [];
  }

  Future<bool> postInteraction(String poddiumId, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/board/$poddiumId/interact'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(data),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Error posting interaction: $e');
      return false;
    }
  }

  Future<void> sendNotification(String message) async {
    try {
      await http.post(
        Uri.parse(ntfyUrl),
        body: message,
      ).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Error sending notification: $e');
    }
  }

  Future<String?> getStorageUrl(String fileName) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/storage/url/$fileName'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body)['url'];
      }
    } catch (e) {
      debugPrint('Error getting storage URL: $e');
    }
    return null;
  }

  Future<bool> uploadFile(File file, {Function(double)? onProgress}) async {
    try {
      final fileName = p.basename(file.path);
      final uploadUrl = await getStorageUrl(fileName);
      
      if (uploadUrl == null) return false;

      final dio = Dio();
      final response = await dio.put(
        uploadUrl,
        data: file.openRead(),
        options: Options(
          headers: {
            'Content-Type': _getContentType(fileName),
            'Content-Length': file.lengthSync(),
          },
        ),
        onSendProgress: (sent, total) {
          if (onProgress != null) {
            onProgress(sent / total);
          }
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error uploading file: $e');
      return false;
    }
  }

  String _getContentType(String fileName) {
    if (fileName.endsWith('.mp4')) return 'video/mp4';
    if (fileName.endsWith('.mp3')) return 'audio/mpeg';
    if (fileName.endsWith('.wav')) return 'audio/wav';
    return 'application/octet-stream';
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/user/profile/$userId'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
    return null;
  }

  Future<bool> updateUserProfile(String userId, Map<String, dynamic> profileData) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/user/profile/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(profileData),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  Future<bool> placeOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/orders/place'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(orderData),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode == 201) {
        sendNotification('Order Placed: ${orderData['item_name']} - ${orderData['type']}');
        return true;
      }
    } catch (e) {
      debugPrint('Error placing order: $e');
    }
    return false;
  }

  Future<List<dynamic>> getRegionalFeed(String region) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/feed/regional?region=$region'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Error fetching regional feed: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> getCreatorEarnings(String creatorId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/creator/$creatorId/earnings'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint('Error fetching earnings: $e');
    }
    return null;
  }

  Future<BrandTheme?> getBrandTheme(String creatorId) async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl/creator/$creatorId/theme'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return BrandTheme.fromJson(json.decode(response.body));
      }
    } catch (e) {
      debugPrint('Error fetching theme: $e');
    }
    return null;
  }

  Future<bool> updateBrandTheme(BrandTheme theme) async {
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/creator/${theme.creatorId}/theme'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(theme.toJson()),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error updating theme: $e');
      return false;
    }
  }

  Future<bool> sendTip(String creatorId, double amount, String boostType) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/tips/send'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'creator_id': creatorId,
          'amount': amount,
          'boost_type': boostType,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode == 201) {
        sendNotification('BOOST! Someone just tipped $amount with a $boostType!');
        return true;
      }
    } catch (e) {
      debugPrint('Error sending tip: $e');
    }
    return false;
  }

  Future<String?> createPoll(String creatorId, String question, List<String> options) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/polls/create'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'creator_id': creatorId,
          'question': question,
          'options': options,
        }),
      ).timeout(const Duration(seconds: 5));
      if (response.statusCode == 201) {
        return json.decode(response.body)['poll_id'];
      }
    } catch (e) {
      debugPrint('Error creating poll: $e');
    }
    return null;
  }

  Future<bool> voteInPoll(String pollId, int optionIndex) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/polls/$pollId/vote'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'option_index': optionIndex}),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Error voting in poll: $e');
    }
    return false;
  }
}
