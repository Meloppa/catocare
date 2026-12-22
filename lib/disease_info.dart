import 'package:flutter/material.dart';
import 'disease_images.dart';
import 'theme.dart';

class DiseaseInfo {
  final String key; // also the prefix of its example photos, e.g. flea_01.jpg
  final String name;
  final IconData icon;
  final String tagline;
  final String about;
  final List<String> signs;
  final String contagious;
  final String advice;
  const DiseaseInfo(this.key, this.name, this.icon, this.tagline, this.about, this.signs, this.contagious, this.advice);
}

const List<DiseaseInfo> kDiseases = [
  DiseaseInfo(
    'healthy',
    'Healthy',
    Icons.verified_user_outlined,
    'A normal, healthy cat with no visible skin issues.',
    'No skin disease pattern was detected among the four classes CatoCare knows.',
    ['Even coat without bald patches', 'No crusts, scabs or redness', 'No excessive scratching'],
    'Not applicable.',
    'A "Healthy" result is not a guarantee. If the skin looks abnormal or the cat is scratching a lot, see a veterinarian.',
  ),
  DiseaseInfo(
    'flea',
    'Flea Allergy',
    Icons.bug_report_outlined,
    'An itchy allergic reaction to flea bites.',
    'An allergic skin reaction to flea saliva. A single flea bite can trigger intense itching in a sensitive cat.',
    ['Intense itching and over-grooming', 'Hair loss, often around the tail base, back and neck', 'Small scabs or red bumps', 'Visible fleas or flea dirt (black specks)'],
    'The allergy itself is not contagious, but fleas can spread between pets.',
    'See a veterinarian. Flea control for the cat and the home is usually part of management.',
  ),
  DiseaseInfo(
    'ringworm',
    'Ringworm',
    Icons.blur_circular,
    'A contagious fungal infection of skin and fur.',
    'A fungal infection of the skin, hair and claws. It is not caused by a worm.',
    ['Circular or patchy hair loss', 'Scaly, crusty or reddened skin', 'Broken hairs, often on the face, ears and paws'],
    'Contagious to other animals and to people. Wash hands after touching the cat and limit contact until a vet advises.',
    'See a veterinarian for a proper test and antifungal treatment. Do not self-treat.',
  ),
  DiseaseInfo(
    'scabies',
    'Scabies',
    Icons.grain,
    'A mite infestation that causes severe itching.',
    'A skin condition caused by burrowing mites that irritate the skin.',
    ['Severe itching', 'Thick crusts, often on the ears, face and neck', 'Hair loss and scratch wounds'],
    'Contagious to other animals and can cause temporary skin irritation in people.',
    'See a veterinarian for diagnosis and anti-mite treatment. Keep the cat apart from other pets until advised.',
  ),
];

DiseaseInfo? infoFor(String label) {
  final l = label.toLowerCase();
  for (final d in kDiseases) {
    if (l.contains(d.key.substring(0, 4))) return d; // heal, flea, ring, scab
  }
  return null;
}

/// Scrollable list of all four classes with example photos.
class DiseaseInfoBody extends StatefulWidget {
  final String? highlight;
  const DiseaseInfoBody({super.key, this.highlight});
  @override
  State<DiseaseInfoBody> createState() => _DiseaseInfoBodyState();
}

class _DiseaseInfoBodyState extends State<DiseaseInfoBody> {
  final keys = {for (final d in kDiseases) d.key: GlobalKey()};

  @override
  void initState() {
    super.initState();
    final hl = widget.highlight == null ? null : infoFor(widget.highlight!);
    if (hl != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = keys[hl.key]?.currentContext;
        if (ctx != null) Scrollable.ensureVisible(ctx, duration: const Duration(milliseconds: 350), alignment: 0.02);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hl = widget.highlight == null ? null : infoFor(widget.highlight!);
    return ListView(padding: const EdgeInsets.fromLTRB(kPad, 8, kPad, 24), children: [
      for (final d in kDiseases) _DiseaseCard(key: keys[d.key], d: d, highlighted: hl == d),
      const Padding(
        padding: EdgeInsets.all(4),
        child: Text("General information only. It does not replace a veterinarian's diagnosis.", style: T.small),
      ),
    ]);
  }
}

class _DiseaseCard extends StatelessWidget {
  final DiseaseInfo d;
  final bool highlighted;
  const _DiseaseCard({super.key, required this.d, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    const divider = Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider(height: 1, color: C.line));
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: C.surface,
        borderRadius: BorderRadius.circular(kRadius + 2),
        border: Border.all(color: highlighted ? C.purple : C.line, width: highlighted ? 2 : 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(kRadius),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            color: C.lavender,
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(14)),
                child: Icon(d.icon, color: C.purple, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(d.name, style: T.h2.copyWith(fontSize: 21)),
                  const SizedBox(height: 2),
                  Text(d.tagline, style: T.small.copyWith(color: C.deep.withOpacity(0.75))),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ExamplePager(diseaseKey: d.key, title: d.name),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: C.lavenderSoft, borderRadius: BorderRadius.circular(kRadius)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.check_circle, color: C.purple, size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Text(d.about, style: T.body.copyWith(fontSize: 14.5))),
                ]),
              ),
              divider,
              const Text('Common Signs', style: T.title),
              for (final s in d.signs)
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.check_circle_outline, color: C.purple, size: 19)),
                    const SizedBox(width: 10),
                    Expanded(child: Text(s, style: T.body.copyWith(fontSize: 14.5))),
                  ]),
                ),
              divider,
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.shield_outlined, color: C.purple, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Contagious?', style: T.title),
                    const SizedBox(height: 3),
                    Text(d.contagious, style: T.body.copyWith(fontSize: 14.5)),
                  ]),
                ),
              ]),
              divider,
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.lightbulb_outline, color: C.purple, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('What to Do', style: T.title),
                    const SizedBox(height: 3),
                    Text(d.advice, style: T.body.copyWith(fontSize: 14.5)),
                  ]),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// Pushed version (used by "About <class>" on the result screen).
class DiseaseInfoPage extends StatelessWidget {
  final String? highlight;
  const DiseaseInfoPage({super.key, this.highlight});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Disease Info')),
        body: DiseaseInfoBody(highlight: highlight),
      );
}
