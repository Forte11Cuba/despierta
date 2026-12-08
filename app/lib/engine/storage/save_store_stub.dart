import 'save_store.dart';

Future<SaveStore> createPlatformStore() async => MemorySaveStore();
