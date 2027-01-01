import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A species the fish ID suggests; [confidence] is 0 to 1.
typedef FishCandidate = ({String slug, double confidence});

/// Why fish ID did not return suggestions.
enum FishIdProblem { off, quota, failed }

class FishIdException implements Exception {
  const FishIdException(this.problem);
  final FishIdProblem problem;
}

abstract class FishIdApi {
  /// Suggests species for the photo at [photoPath], most likely first.
  /// Empty when nothing in the catalogue matches.
  Future<List<FishCandidate>> identify(String photoPath);
}

/// Calls identify-fish, which checks the kill switch, quota and budgets
/// before any AI call, then reads the stored suggestions.
class SupabaseFishIdApi implements FishIdApi {
  SupabaseFishIdApi(this._client);
  final SupabaseClient _client;

  @override
  Future<List<FishCandidate>> identify(String photoPath) async {
    try {
      final res = await _client.functions.invoke(
        'identify-fish',
        files: [await MultipartFile.fromPath('image', photoPath)],
      );
      final data = res.data;
      final runId = data is Map ? data['run_id'] : null;
      if (runId is! String) throw const FishIdException(FishIdProblem.failed);
      final rows = await _client.rpc(
        'my_identification',
        params: {'p_run_id': runId},
      ) as List;
      return [
        for (final r in rows.cast<Map<String, dynamic>>())
          if (r['slug'] case final String slug)
            (slug: slug, confidence: (r['confidence'] as num).toDouble()),
      ];
    } on FunctionException catch (e) {
      final reason = e.details is Map ? (e.details as Map)['error'] : null;
      throw FishIdException(switch (reason) {
        'ai_disabled' || 'budget' => FishIdProblem.off,
        'quota' => FishIdProblem.quota,
        _ => FishIdProblem.failed,
      });
    }
  }
}

/// Fish ID; overridden in main() when Supabase is configured.
final fishIdApiProvider = Provider<FishIdApi?>((ref) => null);
