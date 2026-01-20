import 'package:flutter/material.dart';
import 'package:projectapp/chapter13/part2/bookmodel.dart';

class BookTile extends StatelessWidget {
  final Map<String, dynamic> book;

  const BookTile({super.key, required this.book, required BookModel bookModelObj});

  @override
  Widget build(BuildContext context) {
    final volumeInfo = book["volumeInfo"] ?? {};
    final title = volumeInfo["title"] ?? "No Title";
    final authors = volumeInfo["authors"]?.join(", ") ?? "Unknown";
    final thumbnail = volumeInfo["imageLinks"]?["thumbnail"];

    return Card(
      margin: const EdgeInsets.all(10),
      elevation: 4,
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Author(s): $authors"),
        trailing: thumbnail != null
            ? Image.network(thumbnail, width: 50, fit: BoxFit.cover)
            : const Icon(Icons.book),
      ),
    );
  }
}