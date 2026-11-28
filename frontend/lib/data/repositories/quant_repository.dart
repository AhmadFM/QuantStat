import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/profiler_model.dart';
import '../models/risk_model.dart';

class QuantRepository {
  final DioClient _client;

  QuantRepository(this._client);

  Future<ProfilerResponse> fetchProfiler({
    required String ticker,
    String period = '1y',
  }) async {
    try {
      final response = await _client.dio.get(
        ApiConstants.profilerEndpoint(ticker.trim()),
        queryParameters: {'period': period},
      );
      return ProfilerResponse.fromJson(response.data);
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
          'ticker': ticker.trim(),
          'period': period,
          'investment_amount': investmentAmount,
          'confidence_level': confidenceLevel,
          'days_ahead': daysAhead,
          'iterations': iterations,
        },
      );
      return RiskSimulationResponse.fromJson(response.data);
    } catch (e) {
      throw Exception(_client.parseError(e));
    }
  }
}