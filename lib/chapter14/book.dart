import 'package:flutter/material.dart';
import 'package:projectapp/chapter13/part2/bookmodel.dart';
// ignore: unused_import
import 'book.dart';

class BookTile extends StatelessWidget {
  final BookModel bookModelObj;

  // ignore: use_super_parameters
  const BookTile({Key? key, required this.bookModelObj}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final volume = bookModelObj.volumeInfo;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      elevation: 5,
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    volume.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  /// Authors
                  // ignore: unnecessary_null_comparison
                  volume.authors != null && volume.authors.isNotEmpty
                      ? Text(
                          "Author(s): ${volume.authors.join(", ")}",
                          style: const TextStyle(fontSize: 14),
                        )
                      : const Text("Author(s): Unknown"),
                ],
              ),
            ),

            const SizedBox(width: 10),

            /// Thumbnail
            // ignore: unnecessary_null_comparison
            Image.network(
                    volume.imageLinks.thumbnail,
                    width: 70,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
          ],
        ),
      ),
    );
  }
}