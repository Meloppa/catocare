import 'package:flutter/material.dart';

class DiseaseInfo {
  final String key; // matched against the model label (lower case, contains)
  final String name;
  final String about;
  final List<String> signs;
  final String contagious;
  final String advice;
  const DiseaseInfo(this.key, this.name, this.about, this.signs, this.contagious, this.advice);
}

const List<DiseaseInfo> kDiseases = [
  DiseaseInfo(
    'flea',
    'Flea Allergy',
    'An allergic skin reaction to flea saliva. A single flea bite can trigger intense itching in a sensitive cat.',
    ['Intense itching and over-grooming', 'Hair loss, often around the tail base, back and neck', 'Small scabs or red bumps', 'Visible fleas or flea dirt (black specks)'],
    'The allergy itself is not contagious, but fleas can spread between pets.',
    'See a veterinarian. Flea control for the cat and the home is usually part of management.',
  ),
  DiseaseInfo(
    'ring',
    'Ringworm',
    'A fungal infection of the skin, hair and claws. It is not caused by a worm.',
    ['Circular or patchy hair loss', 'Scaly, crusty or reddened skin', 'Broken hairs, often on the face, ears and paws'],
    'Contagious to other animals and to people. Wash hands after touching the cat and limit contact until a vet advises.',
    'See a veterinarian for a proper test and antifungal treatment. Do not self-treat.',
  ),
  DiseaseInfo(
    'scab',
    'Scabies',
    'A skin condition caused by burrowing mites that irritate the skin.',
    ['Severe itching', 'Thick crusts, often on the ears, face and neck', 'Hair loss and scratch wounds'],
    'Contagious to other animals and can cause temporary skin irritation in people.',
    'See a veterinarian for diagnosis and anti-mite treatment. Keep the cat apart from other pets until advised.',
  ),
  DiseaseInfo(
    'health',
    'Healthy',
    'No skin disease pattern was detected among the four classes CatoCare knows.',
    ['Even coat without bald patches', 'No crusts, scabs or redness', 'No excessive scratching'],
    'Not applicable.',
    'A "Healthy" result is not a guarantee. If the skin looks abnormal or the cat is scratching a lot, see a veterinarian.',
  ),
];

DiseaseInfo? infoFor(String label) {
  final l = label.toLowerCase();
  for (final d in kDiseases) {
    if (l.contains(d.key)) return d;
  }
  return null;
}

class DiseaseInfoPage extends StatelessWidget {
  final String? highlight;
  const DiseaseInfoPage({super.key, this.highlight});

  @override
  Widget build(BuildContext context) {
    final hl = highlight == null ? null : infoFor(highlight!);
    return Scaffold(
      appBar: AppBar(title: const Text('Disease information'), backgroundColor: const Color(0xFFFFF4E2)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        for (final d in kDiseases)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: ExpansionTile(
              initiallyExpanded: hl == d,
              shape: const Border(),
              title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.about, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 10),
                const Text('Common signs', style: TextStyle(fontWeight: FontWeight.w700)),
                for (final s in d.signs) Padding(padding: const EdgeInsets.only(top: 4), child: Text('•  $s')),
                const SizedBox(height: 10),
                const Text('Contagious?', style: TextStyle(fontWeight: FontWeight.w700)),
                Text(d.contagious, style: const TextStyle(height: 1.4)),
                const SizedBox(height: 10),
                const Text('What to do', style: TextStyle(fontWeight: FontWeight.w700)),
                Text(d.advice, style: const TextStyle(height: 1.4)),
              ],
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(4),
          child: Text('General information only. It does not replace a veterinarian\'s diagnosis.', style: TextStyle(fontSize: 12.5, color: Color(0xFF6B5E73))),
        ),
      ]),
    );
  }
}
