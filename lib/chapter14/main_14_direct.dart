//importing the Dart package
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:projectapp/chapter13/part2/bookmodel.dart';

// ignore: unused_import
import '../config.dart';
import 'book.dart';
import 'book_details_page.dart';
// ignore: unused_import
import 'booktile.dart' hide BookTile;

/// Chapter14: Navigation & Routing

class BooksApp extends StatelessWidget {
  const BooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const BooksListing(),
    );
  }
}

//Making HTTP request
// ignore: non_constant_identifier_names
Future<List<BookModel>> makeHttpCall(String apiKey) async {
  final apiEndpoint =
      "https://www.googleapis.com/books/v1/volumes?q=python+coding&key=$apiKey";

  try {
    final response = await http.get(
      Uri.parse(apiEndpoint),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      // ignore: avoid_print
      print('HTTP Error: ${response.statusCode}');
      return [];
    }

    final jsonObject = json.decode(response.body);

    if (jsonObject['items'] == null) {
      // ignore: avoid_print
      print('No items found in response');
      return [];
    }

    final list = jsonObject['items'] as List;

    return list.map((e) => BookModel.fromJson(e)).toList();
  } catch (e) {
    // ignore: avoid_print
    print('Error fetching books: $e');
    return [];
  }
}

class BooksListing extends StatefulWidget {
  const BooksListing({super.key});

  @override
  State<BooksListing> createState() => _BooksListingState();
}

class _BooksListingState extends State<BooksListing> {
  List<BookModel> booksListing = [];
  bool loading = true;
  String errorMessage = '';

  Future<void> fetchBooks() async {
    try {
      // Pastikan config.dart memiliki API key yang benar
      // atau gunakan langsung:
      const apiKey = 'YOUR_ACTUAL_API_KEY_HERE'; // Ganti dengan API key sebenarnya
      
      final response = await makeHttpCall(apiKey);

      setState(() {
        booksListing = response;
        loading = false;
        if (response.isEmpty) {
          errorMessage = 'No books found or API key might be invalid';
        }
      });
    } catch (e) {
      setState(() {
        loading = false;
        errorMessage = 'Error loading books: $e';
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
        title: const Text("Books Listing"),
        actions: [
          if (!loading && booksListing.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() {
                  loading = true;
                  errorMessage = '';
                });
                fetchBooks();
              },
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading books...'),
          ],
        ),
      );
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  loading = true;
                  errorMessage = '';
                });
                fetchBooks();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (booksListing.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "No books found",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: booksListing.length,
      itemBuilder: (context, index) {
        final book = booksListing[index];

        return GestureDetector(
          child: BookTile(bookModelObj: book),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                // ignore: avoid_init_to_null
                var key = null;
                return BookDetailsPage(book: book, key: key,);
              },
            ),
          ),
        );
      },
    );
  }
}