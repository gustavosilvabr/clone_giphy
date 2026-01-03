import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class GifPage extends StatelessWidget {
  final Map<String, dynamic> gifData;

  const GifPage(this.gifData, {super.key});

  @override
  Widget build(BuildContext context) {
    final String? url = gifData['images']?['fixed_height']?['url'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          gifData['title']?.isNotEmpty == true
              ? gifData['title']
              : 'GIF',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              if (url != null && url.isNotEmpty) {
                try {
                  Share.share(url);
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Erro ao compartilhar'),
                    ),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Não foi possível compartilhar este GIF'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Image.network(url ?? ''),
      ),
    );
  }
}
