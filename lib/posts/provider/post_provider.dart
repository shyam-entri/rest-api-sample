import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:rest_api_example/posts/model/post_model.dart';
import 'package:http/http.dart' as http;

class PostProvider extends ChangeNotifier {
  List<PostModel> _posts = [];
  List<PostModel> get posts => _posts;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _error = '';
  String get error => _error;

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = '';
  }

  // API base url
  final String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // function - data fetch - get
  Future<void> fetchPosts() async {
    try {
      setLoading(true);
      _clearError();

      final response = await http.get(
        Uri.parse('$_baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        // log('Connection successfull');
        // log(response.body);

        List<dynamic> jsonData = json.decode(response.body);
        _posts = jsonData.map((post) => PostModel.fromJson(post)).toList();
        print(_posts);
        notifyListeners();
      } else {
        log('Connection terminated : ${response.statusCode}');
      }
    } catch (error) {
      log('Error: $error');
      _setError('Network error: $error');
    } finally {
      setLoading(false);
    }
  }

  // POST - method
  Future<void> addPost(PostModel post) async {
    try {
      setLoading(true);
      _clearError();

      final response = await http.post(
        Uri.parse('$_baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(post.toJson()),
      );

      if (response.statusCode == 201) {
        PostModel newPost = PostModel.fromJson(json.decode(response.body));
        _posts.insert(0, newPost);
        notifyListeners();
      } else {
        _setError('Failed to create post: $_error');
      }
    } catch (e) {
      log('Error: $error');
      _setError('Error creating post: $error');
    } finally {
      setLoading(false);
    }
  }

  //todo:  PUT - update

  // DELETE
  Future<void> deletePost(int postId) async {
    try {
      setLoading(true);
      _clearError();

      final response = await http.delete(
        Uri.parse('$_baseUrl/posts/$postId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        _posts.removeWhere((element) => element.id == postId);
        log(response.statusCode.toString());
        print('deleted');
      } else {
        _setError('Failed to delete post: ${response.statusCode}');
      }
      notifyListeners();
    } catch (e) {
      _setError('Error deleting post: $e');
    } finally {
      setLoading(false);
    }
  }
}
