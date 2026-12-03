import 'package:camel_market/core/data/response/auth/feature_plan_response.dart';
import 'package:camel_market/util/storge/storge.dart';
import 'package:camel_market/util/storge/storge_key.dart';

class FeaturePlansStorage {
  const FeaturePlansStorage._();

  static Future<void> save({
    required int featureType,
    required Map<String, dynamic> response,
  }) {
    return AppStorage.write(StorageKeys.featurePlans(featureType), response);
  }

  static List<FeaturePlan> read({required int featureType}) {
    final raw = AppStorage.read<Map>(StorageKeys.featurePlans(featureType));
    if (raw == null) return const [];

    return FeaturePlanResponse.fromJson(Map<String, dynamic>.from(raw)).data;
  }
}
