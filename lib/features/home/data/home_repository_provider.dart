import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/home_repository.dart';

part 'home_repository_provider.g.dart';

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) =>
    throw UnimplementedError('HomeRepository: no real implementation yet');
