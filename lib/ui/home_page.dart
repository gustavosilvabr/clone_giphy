import 'dart:convert';
import 'package:clone_giphy/services/api.dart';
import 'package:clone_giphy/ui/gif_page.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:transparent_image/transparent_image.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String search = '';
  int offset = 0;

  late Future<Map<String, dynamic>> gifsFuture;

  Future<Map<String, dynamic>> _getGifsWithDelay() async {
    await Future.delayed(const Duration(seconds: 3));
    return _getGifs();
  }

  Future<Map<String, dynamic>> _getGifs() async {
    http.Response response;

    if (search.isEmpty) {
      response = await http.get(trendingApi());
    } else {
      response = await http.get(searchApi(search, offset));
    }

    return json.decode(response.body);
  }

  @override
  void initState() {
    super.initState();
    gifsFuture = _getGifsWithDelay();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: Image.network(
          "https://developers.giphy.com/branch/master/static/header-logo-0fec0225d189bc0eae27dac3e3770582.gif",
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Pesquise aqui',
                labelStyle: TextStyle(color: Colors.white),
              ),
              onSubmitted: (text) {
                setState(() {
                  search = text;
                  offset = 0;
                  gifsFuture = _getGifsWithDelay();
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: gifsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 5,
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Erro ao carregar',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return _createGifTable(snapshot.data!);
              },
            ),
          ),
        ],
      ),
    );
  }

  int _getCount(List data) {
    return search.isEmpty ? data.length : data.length + 1;
  }

  Widget _createGifTable(Map<String, dynamic> snapshotData) {
    final List data = snapshotData['data'];

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _getCount(data),
      itemBuilder: (context, index) {
        if (search.isEmpty || index < data.length) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => GifPage(data[index])),
              );
            },
            onLongPress: () {
              final String? url =
                  data[index]?['images']?['fixed_height']?['url'];

              if (url != null && url.isNotEmpty) {
                try {
                  Share.share(url);
                } catch (_) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Erro ao compartilhar GIF'),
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
            child: FadeInImage.memoryNetwork(
              placeholder: kTransparentImage,
              image: data[index]['images']['fixed_height']['url'],
              fit: BoxFit.cover,
            ),
          );
        } else {
          return GestureDetector(
            onTap: () {
              setState(() {
                offset += 19;
                gifsFuture = _getGifsWithDelay();
              });
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.add, color: Colors.white, size: 70),
                SizedBox(height: 10),
                Text(
                  'Carregar mais...',
                  style: TextStyle(color: Colors.white, fontSize: 22),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}
