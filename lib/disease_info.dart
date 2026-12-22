import 'package:flutter/material.dart';
import 'disease_images.dart';
import 'theme.dart';

class DiseaseInfo {
  final String key; // also the prefix of its example photos, e.g. flea_01.jpg
  final String name;
  final IconData icon;
  final String about;
  final List<String> signs;
  final String contagious;
  final String advice;
  const DiseaseInfo(this.key, this.name, this.icon, this.about, this.signs, this.contagious, this.advice);
}

const List<DiseaseInfo> kDiseases = [
  DiseaseInfo(
    'healthy',
    'Healthy',
    Icons.verified_user_outlined,
    'No skin disease pattern was detected among the four classes CatoCare knows.',
    ['Even coat without bald patches', 'No crusts, scabs or redness', 'No excessive scratching'],
    'Not applicable.',
    'A "Healthy" result is not a guarantee. If the skin looks abnormal or the cat is scratching a lot, see a veterinarian.',
  ),
  DiseaseInfo(
    'flea',
    'Flea Allergy',
    Icons.bug_report_outlined,
    'An allergic skin reaction to flea saliva. A single flea bite can trigger intense itching in a sensitive cat.',
    ['Intense itching and over-grooming', 'Hair loss, often around the tail base, back and neck', 'Small scabs or red bumps', 'Visible fleas or flea dirt (black specks)'],
    'The allergy itself is not contagious, but fleas can spread between pets.',
    'See a veterinarian. Flea control for the cat and the home is usually part of management.',
  ),
  DiseaseInfo(
    'ringworm',
    'Ringworm',
    Icons.blur_circular,
    'A fungal infection of the skin, hair and claws. It is not caused by a worm.',
    ['Circular or patchy hair loss', 'Scaly, crusty or reddened skin', 'Broken hairs, often on the face, ears and paws'],
    'Contagious to other animals and to people. Wash hands after touching the cat and limit contact until a vet advises.',
    'See a veterinarian for a proper test and antifungal treatment. Do not self-treat.',
  ),
  DiseaseInfo(
    'scabies',
    'Scabies',
    Icons.grain,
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
      for (final d in kDiseases)
        Container(
          key: keys[d.key],
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: hl == d ? C.purple : C.line, width: hl == d ? 2 : 1),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: C.lavenderSoft, borderRadius: BorderRadius.circular(10)),
                child: Icon(d.icon, color: C.purple, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(d.name, style: T.h2)),
            ]),
            const SizedBox(height: 14),
            const Text('EXAMPLE PHOTOS', style: T.label),
            const SizedBox(height: 8),
            ExampleStrip(d.key),
            const SizedBox(height: 14),
            Text(d.about, style: T.body),
            const SizedBox(height: 12),
            const Text('Common signs', style: T.title),
            for (final s in d.signs) Padding(padding: const EdgeInsets.only(top: 4), child: Text('•  $s', style: T.body)),
            const SizedBox(height: 12),
            const Text('Contagious?', style: T.title),
            const SizedBox(height: 2),
            Text(d.contagious, style: T.body),
            const SizedBox(height: 12),
            const Text('What to do', style: T.title),
            const SizedBox(height: 2),
            Text(d.advice, style: T.body),
          ]),
        ),
      const Padding(
        padding: EdgeInsets.all(4),
        child: Text("General information only. It does not replace a veterinarian's diagnosis.", style: T.small),
      ),
    ]);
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
