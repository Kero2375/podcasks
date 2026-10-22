import 'package:isar_community/isar.dart';
import 'package:podcasks/data/entities/favourites/fav_item.dart';
import 'package:podcast_search/podcast_search.dart';

abstract class FavouriteRepo {
  Future<bool> addToFavourite(Podcast podcast, {String? eTag, String? lastModified, int? contentLength});

  Future<List<Favourite>> getRawFavourites();

  Future<List<Podcast>> getAllFavourites();

  Future<void> removeFromFavourite(String feedUrl);

  Future<Set<Podcast>> syncFavourites();
}

class FavouriteRepoIsar extends FavouriteRepo {
  Isar? get isar => Isar.getInstance();

  @override
  Future<bool> addToFavourite(Podcast podcast, {String? eTag, String? lastModified, int? contentLength}) async {
    // if ((await isar?.favourites.get(podcast.url.hashCode)) != null) return false;
    await isar?.writeTxn(
      () async => isar?.favourites.put(
        Favourite(
          id: podcast.url?.hashCode ?? 0,
        )..podcast = podcast
         ..lastModified = lastModified
         ..contentLength = contentLength
         ..eTag = eTag,
      ),
    );
    return true;
  }

  @override
  Future<List<Favourite>> getRawFavourites() async {
    return await isar?.favourites.where().findAll() ?? [];
  }

  @override
  Future<List<Podcast>> getAllFavourites() async {
    final all = await getRawFavourites();
    return all.map((e) => e.podcast).toList();
  }

  @override
  Future<void> removeFromFavourite(String feedUrl) async {
    await isar?.writeTxn(
      () async => isar?.favourites.delete(feedUrl.hashCode),
    );
  }

  @override
  Future<Set<Podcast>> syncFavourites() async {
    final fav = await getAllFavourites();

    Set<Podcast> updated = {};

    for (Podcast p in fav) {
      final url = p.url;
      if (url == null) continue;
      final newPod = await Feed.loadFeed(url: url);
      if (newPod.episodes.length != p.episodes.length) {
        await addToFavourite(newPod);
        updated.add(newPod);
      }
    }

    return updated;
  }
  
}

