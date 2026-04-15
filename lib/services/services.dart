import 'dart:convert';
import '../constants/constants.dart';
import '../models/models.dart';
import 'package:http/http.dart' as http;

class AppServices {
  Future<List<AppModel>> fetchdata({int page = 1}) async {
    final String fullUrl =
        '${AppConstants.baseUrl}/movie/popular?api_key=${AppConstants.apiKey}&page=$page';

    print('Gidilen URL: $fullUrl');
    print('$page. sayfa için istek atılıyor...');

    try {
      final response = await http.get(Uri.parse(fullUrl));
      print('Durum Kodu: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        // Results null gelirse veya boş gelirse kontrolü
        final List<dynamic> results = data["results"] ?? [];

        // Daha güvenli map işlemi: Tek bir filmde hata olsa bile diğerleri yüklenir
        List<AppModel> movieList = results
            .map((e) {
              try {
                return AppModel.fromJson(e);
              } catch (error) {
                print("Bir film işlenirken hata oluştu: $error");
                return null; // Hatalı filmi boş dön
              }
            })
            .whereType<AppModel>() // Null olanları listeden temizle
            .toList();

        print('Başarıyla ${movieList.length} film yüklendi.');
        return movieList;
      } else {
        throw Exception('Sunucu hatası: ${response.statusCode}');
      }
    } catch (e) {
      print('FetchData Genel Hata: $e');
      throw Exception('Veri çekme başarısız: $e');
    }
  }

  Future<String?> fetchTrailer(int movieId) async {
    final String url =
        '${AppConstants.baseUrl}/movie/$movieId/videos?api_key=${AppConstants.apiKey}&language=en-US';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data["results"] ?? [];

        for (var video in results) {
          if ((video["type"] == "Trailer" || video["type"] == "Teaser") &&
              video["site"] == "YouTube") {
            return video["key"];
          }
        }
      }
    } catch (e) {
      print("Fragman çekme hatası: $e");
    }
    return null;
  }

  Future<List<AppModel>> searchMovies(String query) async {
    final String url =
        '${AppConstants.baseUrl}/search/movie?api_key=${AppConstants.apiKey}&query=$query&language=tr-TR';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data["results"] ?? [];

        return results
            .map((e) {
              try {
                return AppModel.fromJson(e);
              } catch (error) {
                return null;
              }
            })
            .whereType<AppModel>()
            .toList();
      } else {
        throw Exception('Arama hatası: ${response.statusCode}');
      }
    } catch (e) {
      print("Arama genel hata: $e");
      throw Exception('Arama yapılamadı');
    }
  }
}
