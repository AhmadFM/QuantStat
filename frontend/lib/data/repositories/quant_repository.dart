import '../../core/cache/local_cache_service.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/bank_model.dart';
import '../models/profiler_model.dart';
import '../models/quote_model.dart';
import '../models/risk_model.dart';
import '../models/sector_model.dart';

class QuantRepository {
  final DioClient _client;
  final LocalCacheService _cache;

  QuantRepository(this._client, {LocalCacheService? cache})
      : _cache = cache ?? LocalCacheService();

  Future<bool> checkHealth() async {
    try {
      final response = await _client.dio.getUri(Uri.parse(ApiConstants.healthUrl));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<BankListResponse?> getCachedBanks() async {
    final raw = await _cache.readBanks();
    if (raw == null) return null;
    try {
      return BankListResponse.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<BankListResponse> fetchBanks() async {
    try {
      final response = await _client.dio.get(ApiConstants.banksEndpoint);
      final data = Map<String, dynamic>.from(response.data as Map);
      await _cache.saveBanks(data);
      return BankListResponse.fromJson(data);
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }

  Future<SectorOverviewResponse?> getCachedSectorOverview(String period) async {
    final raw = await _cache.readSectorOverview(period);
    if (raw == null) return null;
    try {
      return SectorOverviewResponse.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<SectorOverviewResponse> fetchSectorOverview({String period = '1y'}) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.sectorOverviewEndpoint,
        queryParameters: {'period': period},
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      await _cache.saveSectorOverview(period, data);
      return SectorOverviewResponse.fromJson(data);
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }

  Future<LiveQuoteResponse> fetchQuote(String ticker) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.marketQuoteEndpoint(ticker.trim()),
      );
      return LiveQuoteResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }

  Future<ProfilerResponse?> getCachedProfiler(String ticker, String period) async {
    final raw = await _cache.readProfiler(ticker.trim().toUpperCase(), period);
    if (raw == null) return null;
    try {
      return ProfilerResponse.fromJson(raw);
    } catch (_) {
      return null;
    }
  }

  Future<ProfilerResponse> fetchProfiler({
    required String ticker,
    String period = '1y',
  }) async {
    try {
      final cleanTicker = ticker.trim().toUpperCase();
      final response = await _client.dio.get(
        ApiConstants.profilerEndpoint(cleanTicker),
        queryParameters: {'period': period},
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      await _cache.saveProfiler(cleanTicker, period, data);
      return ProfilerResponse.fromJson(data);
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }

  Future<RiskSimulationResponse> simulateRisk({
    required String ticker,
    String period = '1y',
    double investmentAmount = 10000000,
    double confidenceLevel = 0.95,
    int daysAhead = 30,
    int iterations = 1000,
  }) async {
    try {
      final response = await _client.dio.post(
        ApiConstants.riskSimulateEndpoint,
        data: {
          'ticker': ticker.trim().toUpperCase(),
          'period': period,
          'investment_amount': investmentAmount,
          'confidence_level': confidenceLevel,
          'days_ahead': daysAhead,
          'iterations': iterations,
        },
      );
      return RiskSimulationResponse.fromJson(Map<String, dynamic>.from(response.data as Map));
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }
}
