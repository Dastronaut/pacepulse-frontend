import '../../features/home/domain/home_repository.dart';
import '../../features/home/domain/home_summary.dart';
import '../fixtures/home_fixtures.dart';

class StubHomeRepository implements HomeRepository {
  const StubHomeRepository({
    this.summary,
    this.latency = const Duration(milliseconds: 700),
    this.failWith,
  });

  final HomeSummary? summary;
  final Duration latency;
  final Object? failWith;

  @override
  Future<HomeSummary> load() async {
    await Future<void>.delayed(latency);
    final failure = failWith;
    if (failure != null) throw failure;
    return summary ?? HomeFixtures.populated;
  }
}
