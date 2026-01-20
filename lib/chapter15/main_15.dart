import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'book.dart';
// ignore: unused_import
import 'book_details_page.dart';
import 'booktile.dart';
// ignore: unused_import
import 'page_not_found.dart';
import 'config.dart'; // <-- ambil apiKey dari sini

void main() {
  runApp(BooksApp());
}

class BooksApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Books API Demo",
      theme: ThemeData(primarySwatch: Colors.blue),
      home: BooksListPage(),
    );
  }
}

class BooksListPage extends StatefulWidget {
  @override
  State<BooksListPage> createState() => _BooksListPageState();
}

class _BooksListPageState extends State<BooksListPage> {
  List<BookModel> books = [];

  @override
  void initState() {
    super.initState();
    makeHttpCall();
  }

  // ========== API CALL ===========
  Future<void> makeHttpCall() async {
    final apiKey = apiKeyGoogle; // <- fix
    final apiEndpoint =
        "https://www.googleapis.com/books/v1/volumes?key=$apiKey&q=python+coding";

    try {
      final http.Response response = await http.get(Uri.parse(apiEndpoint));

      if (response.statusCode == 200) {
        final jsonBody = json.decode(response.body);
        final List items = jsonBody["items"] ?? [];

        setState(() {
          books = items.map((e) => BookModel.fromJson(e)).toList();
        });
      }
    } catch (e) {
      // ignore: avoid_print
      print("ERROR API: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Book List")),
      body: books.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: books.length,
              itemBuilder: (context, index) {
                // ignore: avoid_init_to_null
                var book = null;
                return BookTile(
                  bookModelObj: books[index],
                  book: book,
                );
              },
            ),
    );
  }
}
