import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/repositories/remote_qr_repository.dart';
import '../../domain/repositories/qr_repository.dart';

final qrRepositoryProvider = Provider<QrRepository>((ref) {
  return RemoteQrRepository(ref.watch(dioProvider));
});
