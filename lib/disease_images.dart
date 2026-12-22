import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

/// Example photos live in assets/images/diseases/ and are named
/// <key>_01.jpg, <key>_02.jpg ... where key is healthy, flea, ringworm or scabies.
/// Any number of photos per class is picked up automatically.
class DiseaseImages {
  static Future<Map<String, List<String>>>? _cache;
  static Future<Map<String, List<String>>> load() => _cache ??= _load();

  static Future<Map<String, List<String>>> _load() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final files = manifest.listAssets().where((a) => a.startsWith('assets/images/diseases/')).toList()..sort();
    final map = <String, List<String>>{};
    for (final f in files) {
      final key = f.split('/').last.split('_').first;
      map.putIfAbsent(key, () => []).add(f);
    }
    return map;
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) => Container(color: C.lavender, alignment: Alignment.center, child: const Icon(Icons.image_outlined, color: C.lilac, size: 28));
}

/// First example photo of a class, filling its parent.
class DiseaseThumb extends StatelessWidget {
  final String diseaseKey;
  const DiseaseThumb(this.diseaseKey, {super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, List<String>>>(
        future: DiseaseImages.load(),
        builder: (context, snap) {
          final list = snap.data?[diseaseKey];
          if (list == null || list.isEmpty) return const _Placeholder();
          return Image.asset(list.first, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => const _Placeholder());
        },
      );
}

/// Horizontal strip with every example photo of a class. Tap to enlarge.
class ExampleStrip extends StatelessWidget {
  final String diseaseKey;
  const ExampleStrip(this.diseaseKey, {super.key});

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, List<String>>>(
        future: DiseaseImages.load(),
        builder: (context, snap) {
          final list = snap.data?[diseaseKey] ?? const <String>[];
          if (list.isEmpty) {
            return const SizedBox(height: 132, child: ClipRRect(borderRadius: BorderRadius.all(Radius.circular(12)), child: _Placeholder()));
          }
          return SizedBox(
            height: 132,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    insetPadding: const EdgeInsets.all(16),
                    child: ClipRRect(borderRadius: BorderRadius.circular(kRadius), child: InteractiveViewer(child: Image.asset(list[i]))),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(list[i], width: 176, height: 132, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 176, child: _Placeholder())),
                ),
              ),
            ),
          );
        },
      );
}
