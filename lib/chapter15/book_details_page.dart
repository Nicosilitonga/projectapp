import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:url_launcher/url_launcher.dart';

import 'book.dart';

class BookDetailsPage extends StatelessWidget {
  final BookModel book;

  const BookDetailsPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final title = book.volumeInfo.title ?? "No Title";

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0), // Increased padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              InformationWidget(book: book),
              const SizedBox(height: 16), // Added spacing
              ActionsWidget(book: book),
              const SizedBox(height: 16), // Added spacing
              DescriptionWidget(book: book),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== INFORMATION WIDGET ====================
class InformationWidget extends StatelessWidget {
  final BookModel book;

  const InformationWidget({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final info = book.volumeInfo;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book thumbnail
            if (info.imageLinks?.thumbnail != null)
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    info.imageLinks!.thumbnail!,
                    width: 100,
                    height: 150,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return SizedBox(
                        width: 100,
                        height: 150,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      height: 150,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image_not_supported,
                          color: Colors.grey),
                    ),
                  ),
                ),
              ),

            // Book information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (info.title != null)
                    Text(
                      info.title!,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 8),

                  if (info.subtitle != null)
                    Text(
                      info.subtitle!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[700],
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: 12),

                  if (info.authors != null && info.authors!.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Author(s):',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          info.authors!.join(", "),
                          style: const TextStyle(fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                  if (info.publisher != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Publisher: ${info.publisher}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],

                  if (info.publishedDate != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Published: ${info.publishedDate}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],

                  if (info.pageCount != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      "Pages: ${info.pageCount}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on VolumeInfo {
  get pageCount => null;
}

// ==================== ACTION BUTTONS ====================
class ActionsWidget extends StatelessWidget {
  final BookModel book;

  const ActionsWidget({super.key, required this.book});

  Future<void> _openUrl(String url) async {
    final Uri link = Uri.parse(url);

    if (!await canLaunchUrl(link)) {
      debugPrint("Could not launch $url");
      // Optionally show a snackbar
      return;
    }

    try {
      await launchUrl(
        link,
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint("Error launching URL: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final access = book.accessInfo;
    final sale = book.saleInfo;

    final hasReadLink = access.webReaderLink != null;
    final hasBuyLink = sale.saleability == "FOR_SALE" && sale.buyLink != null;

    // If no actions available
    if (!hasReadLink && !hasBuyLink) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              "No actions available",
              style: TextStyle(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Available Actions",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (hasReadLink)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.menu_book),
                        label: const Text("Read"),
                        onPressed: () => _openUrl(access.webReaderLink!),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),

                if (hasBuyLink)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text("Buy"),
                        onPressed: () => _openUrl(sale.buyLink!),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== DESCRIPTION ====================
class DescriptionWidget extends StatelessWidget {
  final BookModel book;

  const DescriptionWidget({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final desc = book.volumeInfo.description;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.description, size: 20),
                const SizedBox(width: 8),
                Text(
                  "Description",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            desc != null
                ? Text(
                    _cleanDescription(desc),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.justify,
                  )
                : Text(
                    "No description available.",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  // Helper method to clean HTML tags from description
  String _cleanDescription(String description) {
    return description
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove HTML tags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();
  }
}