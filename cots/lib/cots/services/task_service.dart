import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cots/cots/models/task_model.dart';

class TaskService {
  static const String baseUrl = 'https://rpblbedyqmnzpowbumzd.supabase.co/rest/v1/tasks';
  static const String apiKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJwYmxiZWR5cW1uenBvd2J1bXpkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTgxMjcxMjYsImV4cCI6MjA3MzcwMzEyNn0.QaMJlyqhZcPorbFUpImZAynz3o2l0xDfq_exf2wUrTs';

  Map<String, String> get _headers => {
    'apikey': apiKey,
    'Authorization': 'Bearer $apiKey',
    'Content-Type': 'application/json',
    'Prefer': 'return=representation', 
  };

  Future<List<Task>> getTasks() async {
    final response = await http.get(Uri.parse('$baseUrl?select=*'), headers: _headers);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Task.fromJson(e)).toList();
    } else {
      throw Exception('Gagal mendapatkan tugas');
    }
  }

  Future<bool> addTask(Task task) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: _headers,
      body: jsonEncode(task.toJson()),
    );
    return response.statusCode == 201;
  }

  Future<bool> updateTask(int id, Map<String, dynamic> data) async {
    final response = await http.patch(
      Uri.parse('$baseUrl?id=eq.$id'), 
      headers: _headers,
      body: jsonEncode(data),
    );
    return response.statusCode == 200 || response.statusCode == 204;
  }
}
