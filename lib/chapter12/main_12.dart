import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

void main() {
  runApp(const BooksApp());
}

/// Making HTTP request
Future<String> makeHttpCall() async {
  final apiKey = YOUR_API_KEY; // dari config.dart
  final apiEndpoint =
      'https://www.googleapis.com/books/v1/volumes?q=python+coding&key=$apiKey';

  final response = await http.get(
    Uri.parse(apiEndpoint),
    headers: {'Accept': 'application/json'},
  );

  if (response.statusCode == 200) {
    return response.body;
  } else {
    throw Exception('Failed to load books');
  }
}

class BooksApp extends StatelessWidget {
  const BooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BooksListing(),
    );
  }
}

class BooksListing extends StatefulWidget {
  const BooksListing({super.key});

  @override
  State<BooksListing> createState() => _BooksListingState();
}

class _BooksListingState extends State<BooksListing> {
  String? booksResponse;
  bool isLoading = true;
  String? errorMessage;

  /// Fetch books asynchronously
  Future<void> fetchBooks() async {
    try {
      final response = await makeHttpCall();
      setState(() {
        booksResponse = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Books API'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage != null
                  ? Text(
                      errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    )
                  : Text(
                      'Google Books API Response:\n\n$booksResponse',
                    ),
        ),
      ),
    );
  }
}
