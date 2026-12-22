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
  Widget build(BuildContext context) => Container(color: C.lavender, alignment: Alignment.center, child: const Icon(Icons.image_outlined, color: C.lilac, size: 32));
}

void _zoom(BuildContext context, String asset) => showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: ClipRRect(borderRadius: BorderRadius.circular(kRadius), child: InteractiveViewer(child: Image.asset(asset))),
      ),
    );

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

/// Large swipeable example photos with dots, "See all" and tap-to-zoom.
class ExamplePager extends StatefulWidget {
  final String diseaseKey;
  final String title;
  const ExamplePager({super.key, required this.diseaseKey, required this.title});
  @override
  State<ExamplePager> createState() => _ExamplePagerState();
}

class _ExamplePagerState extends State<ExamplePager> {
  int index = 0;

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, List<String>>>(
        future: DiseaseImages.load(),
        builder: (context, snap) {
          final list = snap.data?[widget.diseaseKey] ?? const <String>[];
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(child: Text('Example Photos', style: T.title)),
              if (list.length > 1)
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 8)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PhotoGridPage(title: widget.title, images: list))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('See all', style: TextStyle(color: C.purple)),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_forward, size: 16, color: C.purple),
                  ]),
                ),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(kRadius),
              child: SizedBox(
                height: 210,
                width: double.infinity,
                child: list.isEmpty
                    ? const _Placeholder()
                    : PageView.builder(
                        itemCount: list.length,
                        onPageChanged: (i) => setState(() => index = i),
                        itemBuilder: (context, i) => GestureDetector(
                          onTap: () => _zoom(context, list[i]),
                          child: Image.asset(list[i], fit: BoxFit.cover, errorBuilder: (_, __, ___) => const _Placeholder()),
                        ),
                      ),
              ),
            ),
            if (list.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (var i = 0; i < list.length; i++)
                    Container(
                      width: i == index ? 18 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(color: i == index ? C.deep : C.line, borderRadius: BorderRadius.circular(4)),
                    ),
                ]),
              ),
          ]);
        },
      );
}

class PhotoGridPage extends StatelessWidget {
  final String title;
  final List<String> images;
  const PhotoGridPage({super.key, required this.title, required this.images});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('$title photos')),
        body: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          padding: const EdgeInsets.all(kPad),
          children: [
            for (final a in images)
              GestureDetector(
                onTap: () => _zoom(context, a),
                child: ClipRRect(borderRadius: BorderRadius.circular(kRadius), child: Image.asset(a, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const _Placeholder())),
              ),
          ],
        ),
      );
}
