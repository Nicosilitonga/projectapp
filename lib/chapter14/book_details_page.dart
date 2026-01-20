import 'package:flutter/material.dart';
import 'package:projectapp/chapter13/part2/bookmodel.dart';

// ignore: unused_import
import 'book.dart' hide BookModel;

class BookDetailsPage extends StatelessWidget {
  final BookModel book;
  const BookDetailsPage({required Key key, required this.book}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    //Added Scaffold
    return Scaffold(
      appBar: AppBar(title: Text(book.volumeInfo.title)),
      body: Center(child: Text(book.volumeInfo.description)),
    );
  }
}