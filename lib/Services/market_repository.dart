import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../Model/chartModel.dart';
import '../Model/coinModel.dart';
import '../Model/coin_search_result.dart';

sealed class MarketException implements Exception {
  String get message;
}

class RateLimited extends MarketException {
  @override
  String get message => 'Market data rate limited. Please try again in a minute.';
}

class Offline extends MarketException {
  @override
  String get message => 'No internet connection. Please check your network.';
}

class ServerError extends MarketException {
  final int statusCode;
  ServerError(this.statusCode);
  @override
  String get message => 'Server error ($statusCode). Please try again later.';
}

class BadData extends MarketException {
  @override
  String get message => 'Failed to parse market data. Please try again.';
}

class Unexpected extends MarketException {
  @override
  String get message => 'Something went wrong. Please try again.';
}

class MarketRepository {
  final http.Client _client;
  final DateTime Function() _now;
  MarketRepository({http.Client? client, DateTime Function()? now})
      : _client = client ?? http.Client(),
        _now = now ?? DateTime.now;

  static final MarketRepository instance = MarketRepository();

  List<CoinModel>? _cachedCoins;
  DateTime? _lastUpdated;
  Future<List<CoinModel>>? _inFlightFuture;
  DateTime? _lastAttemptTime;
  int _failures = 0;
  MarketException? _lastMarketException;

  final Map<String, double> _priceCache = {};
  final Map<String, DateTime> _priceCacheTime = {};
  final Map<String, Future<double>> _inFlightPrices = {};
  int _priceFailures = 0;
  DateTime? _lastPriceAttemptTime;

  final Map<String, ({DateTime at, List<ChartModel> data})> _ohlcCache = {};
  final Map<String, Future<List<ChartModel>>> _inFlightOhlc = {};
  final Map<String, ({DateTime at, List<CoinSearchResult> results})>
      _searchCache = {};
  final Map<String, Future<List<CoinSearchResult>>> _inFlightSearches = {};

  static const Duration _searchCacheDuration = Duration(minutes: 5);

  DateTime? get lastUpdated => _lastUpdated;

  bool get isStale {
    if (_cachedCoins == null) return false;
    if (_lastUpdated == null) return true;
    return DateTime.now().difference(_lastUpdated!).inSeconds >= 60;
  }

  Future<List<CoinModel>> getMarkets({bool force = false}) async {
    final now = DateTime.now();

    // 1. If a request is already in flight, return that same Future
    if (_inFlightFuture != null) {
      return _inFlightFuture!;
    }

    // 2. Fresh cache return when force is false and cache is under 60 seconds old
    if (!force && _cachedCoins != null && _lastUpdated != null) {
      if (now.difference(_lastUpdated!).inSeconds < 60) {
        return _cachedCoins!;
      }
    }

    // 3. Back-off after failures check (regardless of force)
    if (_lastAttemptTime != null && _failures > 0) {
      final backoffSeconds = min(60, 10 * pow(2, _failures - 1).toInt());
      if (now.difference(_lastAttemptTime!).inSeconds < backoffSeconds) {
        if (_cachedCoins != null) {
          return _cachedCoins!;
        }
        throw _lastMarketException ?? RateLimited();
      }
    }

    // 4. Minimum 10-second interval between API calls to ALL callers (regardless of force)
    if (_lastAttemptTime != null) {
      if (now.difference(_lastAttemptTime!).inSeconds < 10) {
        if (_cachedCoins != null) {
          return _cachedCoins!;
        }
        throw RateLimited();
      }
    }

    _lastAttemptTime = now;
    _inFlightFuture = _fetchMarketsApi();

    try {
      final result = await _inFlightFuture!;
      return result;
    } finally {
      _inFlightFuture = null;
    }
  }

  Future<List<CoinSearchResult>> searchCoins(
    String query, {
    Future<void>? abortTrigger,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) return const [];

    final cacheKey = normalizedQuery.toLowerCase();
    final cached = _searchCache[cacheKey];
    if (cached != null) {
      if (DateTime.now().difference(cached.at) < _searchCacheDuration) {
        return cached.results;
      }
      _searchCache.remove(cacheKey);
    }

    final inFlight = _inFlightSearches[cacheKey];
    if (inFlight != null) return inFlight;

    final future = _fetchCoinSearch(normalizedQuery, cacheKey, abortTrigger);
    _inFlightSearches[cacheKey] = future;
    abortTrigger?.then((_) {
      if (identical(_inFlightSearches[cacheKey], future)) {
        _inFlightSearches.remove(cacheKey);
      }
    });
    return future.whenComplete(() {
      if (identical(_inFlightSearches[cacheKey], future)) {
        _inFlightSearches.remove(cacheKey);
      }
    });
  }

  Future<List<CoinSearchResult>> _fetchCoinSearch(
    String query,
    String cacheKey,
    Future<void>? abortTrigger,
  ) async {
    final uri = Uri.https('api.coingecko.com', '/api/v3/search', {
      'query': query,
    });
    final request = http.AbortableRequest(
      'GET',
      uri,
      abortTrigger: abortTrigger ?? Completer<void>().future,
    )..headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      });

    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 429) throw RateLimited();
      if (response.statusCode != 200) {
        throw ServerError(response.statusCode);
      }

      try {
        final decoded = jsonDecode(response.body);
        if (decoded is! Map || decoded['coins'] is! List) {
          throw const FormatException('Invalid CoinGecko search response.');
        }
        final results = (decoded['coins'] as List)
            .map((coin) => CoinSearchResult.fromJson(
                  Map<String, dynamic>.from(coin as Map),
                ))
            .toList(growable: false);
        final cachedResults = List<CoinSearchResult>.unmodifiable(results);
        _searchCache[cacheKey] = (
          at: DateTime.now(),
          results: cachedResults,
        );
        return cachedResults;
      } catch (error) {
        if (error is MarketException) rethrow;
        throw BadData();
      }
    } catch (error) {
      if (error is MarketException) rethrow;
      debugPrint('_fetchCoinSearch error: $error');
      if (error is IOException ||
          error is http.ClientException ||
          error is TimeoutException) {
        throw Offline();
      }
      throw Unexpected();
    }
  }

  Future<List<CoinModel>> _fetchMarketsApi() async {
    const url = 'https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&sparkline=true';

    try {
      final response = await _client.get(Uri.parse(url), headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      }).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        try {
          final coins = coinModelFromJson(response.body);
          _cachedCoins = coins;
          _lastUpdated = DateTime.now();
          _failures = 0;
          _lastMarketException = null;
          return coins;
        } catch (e) {
          final ex = BadData();
          _lastMarketException = ex;
          _failures = min(10, _failures + 1);
          if (_cachedCoins != null) {
            return _cachedCoins!;
          }
          throw ex;
        }
      } else if (response.statusCode == 429) {
        final ex = RateLimited();
        _lastMarketException = ex;
        _failures = min(10, _failures + 1);
        if (_cachedCoins != null) {
          return _cachedCoins!;
        }
        throw ex;
      } else {
        final ex = ServerError(response.statusCode);
        _lastMarketException = ex;
        _failures = min(10, _failures + 1);
        if (_cachedCoins != null) {
          return _cachedCoins!;
        }
        throw ex;
      }
    } catch (e) {
      if (e is MarketException) {
        rethrow;
      }
      debugPrint('_fetchMarketsApi error: $e');
      final ex = (e is IOException || e is http.ClientException || e is TimeoutException) ? Offline() : Unexpected();
      _lastMarketException = ex;
      _failures = min(10, _failures + 1);
      if (_cachedCoins != null) {
        return _cachedCoins!;
      }
      throw ex;
    }
  }

  Future<double> getFreshPrice(String coinId) async {
    final now = DateTime.now();

    // 1. In-flight de-duplication per coin
    if (_inFlightPrices.containsKey(coinId)) {
      return _inFlightPrices[coinId]!;
    }

    // 2. Cache each coin's price for 10 seconds
    if (_priceCache.containsKey(coinId) && _priceCacheTime.containsKey(coinId)) {
      if (now.difference(_priceCacheTime[coinId]!).inSeconds < 10) {
        return _priceCache[coinId]!;
      }
    }

    // 3. Back-off after failures check
    if (_lastPriceAttemptTime != null && _priceFailures > 0) {
      final backoffSeconds = min(60, 10 * pow(2, _priceFailures - 1).toInt());
      if (now.difference(_lastPriceAttemptTime!).inSeconds < backoffSeconds) {
        return _getFallbackPrice(coinId);
      }
    }

    _lastPriceAttemptTime = now;
    final future = _fetchFreshPriceApi(coinId);
    _inFlightPrices[coinId] = future;

    try {
      final price = await future;
      return price;
    } catch (e) {
      return _getFallbackPrice(coinId);
    } finally {
      _inFlightPrices.remove(coinId);
    }
  }

  Future<double> _fetchFreshPriceApi(String coinId) async {
    final url = 'https://api.coingecko.com/api/v3/simple/price?ids=${Uri.encodeQueryComponent(coinId)}&vs_currencies=usd';

    try {
      final response = await _client.get(Uri.parse(url), headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      }).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final usdPrice = data[coinId]?['usd'];
        if (usdPrice != null) {
          final price = (usdPrice as num).toDouble();
          if (price.isFinite && price > 0) {
            _priceCache[coinId] = price;
            _priceCacheTime[coinId] = DateTime.now();
            _priceFailures = 0;
            return price;
          }
        }
      }
    } catch (e) {
      debugPrint('_fetchFreshPriceApi error: $e');
    }

    _priceFailures = min(10, _priceFailures + 1);
    return _getFallbackPrice(coinId);
  }

  Future<List<ChartModel>> getOhlc(String coinId, int days) {
    final key = '$coinId|$days';

    final cached = _ohlcCache[key];
    if (cached != null && _now().difference(cached.at) < _ohlcCacheTtl(days)) {
      _logOhlc(coinId, days, 'cache hit');
      return Future.value(cached.data);
    }

    if (_inFlightOhlc.containsKey(key)) {
      return _inFlightOhlc[key]!;
    }

    final future = _fetchOhlc(key, coinId, days);
    _inFlightOhlc[key] = future;
    return future.whenComplete(() {
      _inFlightOhlc.remove(key);
    });
  }

  void _logOhlc(String coinId, int days, String outcome) {
    if (kDebugMode) {
      debugPrint('OHLC $coinId|$days: $outcome');
    }
  }

  Duration _ohlcCacheTtl(int days) {
    if (days <= 1) return const Duration(seconds: 60);
    if (days >= 7 && days <= 30) return const Duration(minutes: 5);
    if (days >= 90) return const Duration(minutes: 10);
    return const Duration(seconds: 60);
  }

  Future<List<ChartModel>> _fetchOhlc(String key, String coinId, int days) async {
    final url =
        'https://api.coingecko.com/api/v3/coins/${Uri.encodeComponent(coinId)}/ohlc?vs_currency=usd&days=$days';
    int? statusCode;

    try {
      final response = await _client.get(Uri.parse(url), headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      }).timeout(const Duration(seconds: 15));
      statusCode = response.statusCode;

      if (response.statusCode == 200) {
        try {
          final raw = json.decode(response.body) as List;
          final data = raw.map((e) => ChartModel.fromJson(e as List)).toList();
          _ohlcCache[key] = (at: _now(), data: data);
          _logOhlc(coinId, days, 'network 200 (${data.length} candles)');
          return data;
        } catch (_) {
          throw BadData();
        }
      } else if (response.statusCode == 429) {
        throw RateLimited();
      } else {
        throw ServerError(response.statusCode);
      }
    } catch (e) {
      MarketException ex;
      if (e is MarketException) {
        ex = e;
      } else if (e is FormatException || e is TypeError) {
        ex = BadData();
      } else if (e is IOException || e is http.ClientException || e is TimeoutException) {
        ex = Offline();
      } else {
        if (kDebugMode) debugPrint('_fetchOhlc error: $e');
        ex = Unexpected();
      }

      final stale = _ohlcCache[key];
      final responseStatus = statusCode == null ? 'HTTP no response' : 'HTTP $statusCode';
      if (stale != null) {
        _logOhlc(coinId, days, '$responseStatus, served stale cache');
        return stale.data;
      }
      _logOhlc(coinId, days, '$responseStatus, no cache -> error');
      throw ex;
    }
  }

  double _getFallbackPrice(String coinId) {
    if (_cachedCoins != null && _lastUpdated != null) {
      if (DateTime.now().difference(_lastUpdated!).inSeconds < 60) {
        final match = _cachedCoins!.firstWhere(
          (c) => c.id == coinId,
          orElse: () => CoinModel(
            id: '',
            symbol: '',
            name: '',
            image: '',
            currentPrice: -1,
            marketCapRank: 0,
            totalVolume: 0,
            high24H: 0,
            low24H: 0,
            priceChange24H: 0,
            marketCapChangePercentage24H: 0,
            sparklineIn7D: SparklineIn7D(price: []),
          ),
        );
        if (match.currentPrice.isFinite && match.currentPrice > 0) {
          return match.currentPrice;
        }
      }
    }
    throw Exception('Could not get a current price. Please try again.');
  }
}
