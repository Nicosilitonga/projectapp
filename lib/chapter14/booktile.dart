import 'package:flutter/material.dart';
import 'package:projectapp/chapter13/part2/bookmodel.dart';
// ignore: unused_import
import 'book.dart';

class BookTile extends StatelessWidget {
  final BookModel bookModelObj;

  const BookTile({
    super.key,
    required this.bookModelObj,
  });

  @override
  Widget build(BuildContext context) {
    final title = bookModelObj.volumeInfo.title;
    final authors = bookModelObj.volumeInfo.authors.join(", ");
    final thumbnail = bookModelObj.volumeInfo.imageLinks.thumbnail;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 5,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            /// LEFT TEXT SECTION
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Author(s): $authors",
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),

            /// RIGHT IMAGE SECTION
            // ignore: unnecessary_null_comparison
            ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      thumbnail,
                      height: 70,
                      width: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}