
import 'package:flutter/material.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/screens/detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    final favoriteCandis =
        candiList.where((candi) => candi.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Candi'),
      ),
      body: favoriteCandis.isEmpty
          ? const Center(
              child: Text(
                'Belum ada candi favorit',
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              itemCount: favoriteCandis.length,
              itemBuilder: (context, index) {
                final candi = favoriteCandis[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: Image.asset(
                      candi.imageAsset,
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                    ),
                    title: Text(candi.name),
                    subtitle: Text(candi.location),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.favorite,
                        color: Colors.red,
                      ),
                      onPressed: () {
                        setState(() {
                          candi.isFavorite = false;
                        });
                      },
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DetailScreen(candi: candi),
                        ),
                      );

                      setState(() {});
                    },
                  ),
                );
              },
            ),
    );
  }
}
