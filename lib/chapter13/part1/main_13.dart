//importing the Dart package
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Pastikan GOOGLE_BOOKS_API_KEY ada di sini
import 'booktile.dart';

/// Chapter13: Data Modeling
void main() => runApp(BooksApp());

// ignore: use_key_in_widget_constructors
class BooksApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BooksListing(),
    );
  }
}

// ====== HTTP REQUEST FUNCTION ======
Future<dynamic> makeHttpCall() async {
  final apiKey = GOOGLE_BOOKS_API_KEY; // <-- gunakan API KEY kamu
  final apiEndpoint =
      "https://www.googleapis.com/books/v1/volumes?q=python+coding&key=$apiKey";

  final http.Response response = await http
      .get(Uri.parse(apiEndpoint), headers: {'Accept': 'application/json'});

  if (response.statusCode != 200) {
    // ignore: avoid_print
    print("Error: ${response.statusCode}");
    return {"items": []};
  }

  final jsonObject = json.decode(response.body);
  // ignore: avoid_print
  print(jsonObject); // Debug

  return jsonObject;
}

// ignore: camel_case_types
mixin GOOGLE_BOOKS_API_KEY {
}

// ====== LIST PAGE ======
// ignore: use_key_in_widget_constructors
class BooksListing extends StatefulWidget {
  @override
  // ignore: library_private_types_in_public_api
  _BooksListingState createState() => _BooksListingState();
}

class _BooksListingState extends State<BooksListing> {
  List<dynamic> booksListing = [];

  fetchBooks() async {
    var response = await makeHttpCall();

    setState(() {
      booksListing = response["items"] ?? []; // aman dari null
    });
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
      ),
      body: booksListing.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: booksListing.length,
              itemBuilder: (context, index) {
                return BookTile(
                  key: ValueKey(index),
                  book: booksListing[index],
                );
              },
            ),
    );
  }
}