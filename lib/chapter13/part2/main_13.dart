//importing the Dart package
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ignore: unused_import
 // Kalau tidak dipakai, hapus baris ini.
import 'bookmodel.dart';
import 'booktile.dart';

// API Key Google Books
// ignore: constant_identifier_names
const String GOOGLE_BOOKS_API_KEY = "AIzaSyAi_JuijehIcZiMzm7Z4IktGxKnrKiyhok";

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

// ======================= API CALL =========================

Future<List<BookModel>> makeHttpCall() async {
  final apiEndpoint =
      "https://www.googleapis.com/books/v1/volumes?key=$GOOGLE_BOOKS_API_KEY&q=python+coding";

  final response = await http.get(
    Uri.parse(apiEndpoint),
    headers: {'Accept': 'application/json'},
  );

  final jsonObject = json.decode(response.body);

  // Jika tidak ada books
  if (jsonObject['items'] == null) return [];

  var list = jsonObject['items'] as List;

  return list.map((e) => BookModel.fromJson(e)).toList();
}

// ======================= UI =========================

class BooksListing extends StatefulWidget {
  const BooksListing({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BooksListingState createState() => _BooksListingState();
}

class _BooksListingState extends State<BooksListing> {
  List<BookModel>? booksListing;
  bool isLoading = true;

  fetchBooks() async {
    try {
      var response = await makeHttpCall();
      setState(() {
        booksListing = response;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // ignore: avoid_print
      print("Error fetching books: $e");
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
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : booksListing == null || booksListing!.isEmpty
              ? const Center(child: Text("No books found"))
              : ListView.builder(
                  itemCount: booksListing!.length,
                  itemBuilder: (context, index) {
                    return BookTile(
                      bookModelObj: booksListing![index], book: {},
                    );
                  },
                ),
    );
  }
}