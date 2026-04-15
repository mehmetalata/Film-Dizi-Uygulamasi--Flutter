import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/favorite_service.dart';
import '../widgets/movie_card.dart';

class FavoritesView extends StatefulWidget {
  const FavoritesView({
    super.key,
    required List<AppModel> allMovies,
  }); // Uyumluluk için

  @override
  State<FavoritesView> createState() => _FavoritesViewState();
}

class _FavoritesViewState extends State<FavoritesView> {
  List<AppModel> _favs = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() async {
    final data = await FavoriteService.getSavedFavorites();
    setState(() => _favs = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text("Favorilerim")),
      body: _favs.isEmpty
          ? const Center(
              child: Text(
                "Henüz favori yok",
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              itemCount: _favs.length,
              itemBuilder: (context, index) =>
                  MovieCard(movie: _favs[index], onTap: () {}),
            ),
    );
  }
}
