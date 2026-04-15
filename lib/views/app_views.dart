import 'package:film_dizi_uygulamasi/models/models.dart';
import 'package:film_dizi_uygulamasi/services/services.dart';
import 'package:film_dizi_uygulamasi/views/movie_detail_view.dart';
import 'package:film_dizi_uygulamasi/widgets/movie_card.dart';
import 'package:film_dizi_uygulamasi/views/favorites.dart'; // Favoriler sayfası için
import 'package:flutter/material.dart';

class AppViews extends StatefulWidget {
  const AppViews({super.key});

  @override
  State<AppViews> createState() => _AppViewsState();
}

class _AppViewsState extends State<AppViews> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  List<AppModel> _allMovies = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _fetchNextPage();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !_isLoading) {
        _fetchNextPage();
      }
    });
  }

  Future<void> _fetchNextPage() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      print('UI: Veri çekme işlemi başlatıldı...');
      final newMovies = await AppServices().fetchdata(page: _currentPage);

      if (mounted) {
        setState(() {
          _allMovies.addAll(newMovies);
          _currentPage++;
          _isLoading = false;
        });
        print(
          'UI: Liste güncellendi. Toplam film sayısı: ${_allMovies.length}',
        );
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print('UI: Veri çekme hatası: $e');
    }
  }

  void _onSearch(String query) async {
    if (query.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final results = await AppServices().searchMovies(query);
      if (mounted) {
        setState(() {
          _allMovies = results;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print('UI: Arama hatası: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.black,
      centerTitle: true,
      title: _isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Film Ara...",
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
              onSubmitted: (value) => _onSearch(value),
            )
          : const Text(
              'Movie App',
              style: TextStyle(
                color: Color(0xFFE50914),
                fontWeight: FontWeight.bold,
              ),
            ),
      actions: [
        IconButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FavoritesView(allMovies: _allMovies),
              ),
            );
          },
          icon: const Icon(Icons.favorite, color: Colors.red),
        ),
        IconButton(
          onPressed: () {
            setState(() {
              if (_isSearching) {
                _isSearching = false;
                _searchController.clear();
                _allMovies.clear();
                _currentPage = 1;
                _fetchNextPage();
              } else {
                _isSearching = true;
              }
            });
          },
          icon: Icon(
            _isSearching ? Icons.close : Icons.search,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    print(
      "BUILD ANI: Liste uzunluğu = ${_allMovies.length}, Yükleniyor mu? = $_isLoading",
    );
    // Veri yükleniyor ve liste henüz boşsa loading göster
    if (_allMovies.isEmpty && _isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE50914)),
      );
    }

    // Yükleme bitti ama liste hala boşsa hata ekranı göster
    if (!_isLoading && _allMovies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.movie_filter_outlined,
              color: Colors.grey,
              size: 80,
            ),
            const SizedBox(height: 16),
            const Text(
              "Filmler yüklenemedi. Lütfen internet bağlantınızı kontrol ediniz",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            TextButton(
              onPressed: () {
                _currentPage = 1;
                _allMovies.clear();
                _fetchNextPage();
              },
              child: const Text(
                "Tekrar Dene",
                style: TextStyle(color: Color(0xFFE50914)),
              ),
            ),
          ],
        ),
      );
    }

    // Liste doluysa ListView'ı render et
    return ListView.builder(
      controller: _scrollController,
      itemCount: _allMovies.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < _allMovies.length) {
          final movieData = _allMovies[index];
          return MovieCard(
            movie: movieData,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MovieDetailView(datas: movieData),
                ),
              );
            },
          );
        } else {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)),
            ),
          );
        }
      },
    );
  }
}
