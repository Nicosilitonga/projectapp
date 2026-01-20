import 'package:flutter/material.dart';
import 'book.dart';

class BookTile extends StatelessWidget {
  final BookModel bookModelObj;

  // ignore: use_super_parameters
  const BookTile({
    Key? key,
    required this.bookModelObj, required BookModel book,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final volume = bookModelObj.volumeInfo;
    final title = volume.title ?? "No Title";
    final authors = volume.authors?.join(", ") ?? "Unknown Author";

    final thumbnail = volume.imageLinks?.thumbnail;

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
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Author(s): $authors",
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),

            // Thumbnail aman → dicek null
            thumbnail != null
                ? Image.network(
                    thumbnail,
                    width: 80,
                    height: 100,
                    fit: BoxFit.cover,
                  )
                : Container(
                    width: 80,
                    height: 100,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.image_not_supported),
                  ),
          ],
        ),
      ),
    );
  }
}