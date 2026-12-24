import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers.dart';
import '../domain/channel.dart';

final channelRepositoryProvider = Provider<ChannelRepository>((_) => throw UnimplementedError());
final channelProvider = StreamProvider.autoDispose.family<List<ChannelPost>, String>((ref, id) => ref.watch(channelRepositoryProvider).watch(id));
final mutedProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) => ref.watch(channelRepositoryProvider).isMuted(id));
final unreadProvider = FutureProvider<Map<String, int>>((ref) {
  ref.watch(userIdProvider);
  return ref.watch(channelRepositoryProvider).unread();
});
