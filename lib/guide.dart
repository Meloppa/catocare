import 'package:flutter/material.dart';
import 'theme.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  static const steps = [
    ['Take or choose a photo', 'On Home, tap Take Photo to use the camera, or Choose from Gallery to pick a photo you already have. Use one clear photo of one affected area.'],
    ['Mark the body location (optional)', 'Tap where the problem is: face / ears, neck, back, tail base, legs or belly. It is only a hint and never changes the prediction.'],
    ['Tap Analyse photo', 'The analysis runs on your phone and takes a few seconds. CatoCare does not upload your photo.'],
    ['Read the result', 'You see the most likely condition and a confidence score for all four classes: Healthy, Flea Allergy, Ringworm and Scabies.'],
    ['Decide what to do next', 'Save or share the PDF report, read more about the condition, or find a vet clinic near you. When in doubt, see a veterinarian.'],
  ];

  static const tips = [
    'Use bright, natural light and avoid flash glare.',
    'Hold the camera steady and keep the skin in focus.',
    'Get close enough that the affected skin fills most of the frame.',
    'Part the fur gently so the skin is visible.',
    'Photograph one cat and one area at a time.',
  ];

  @override
  Widget build(BuildContext context) {
    Widget bullet(String t, IconData icon) => Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, color: C.purple, size: 18)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: T.body.copyWith(fontSize: 14.5))),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('How to use CatoCare')),
      body: ListView(padding: const EdgeInsets.fromLTRB(kPad, 4, kPad, 28), children: [
        const Text('Five steps from photo to result.', style: T.small),
        const SizedBox(height: 14),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CardBox(
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: C.deep, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: const TextStyle(color: C.cream, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(steps[i][0], style: T.title),
                    const SizedBox(height: 4),
                    Text(steps[i][1], style: T.body.copyWith(fontSize: 14.5)),
                  ]),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 10),
        CardBox(
          color: C.lavenderSoft,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tips for a good photo', style: T.h2),
            for (final t in tips) bullet(t, Icons.check_circle_outline),
          ]),
        ),
        const SizedBox(height: 14),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Understanding your result', style: T.h2),
            const SizedBox(height: 6),
            Text('The confidence score shows how sure the model is, not whether it is correct. A high score on a poor photo can still be wrong.', style: T.body.copyWith(fontSize: 14.5)),
            bullet('Low confidence (below 60%): retake the photo in better light and closer to the skin.', Icons.warning_amber_rounded),
            bullet('Two classes close (gap under 30 points): the model cannot separate them. Retake the photo, or ask a vet.', Icons.warning_amber_rounded),
            bullet('A Healthy result does not rule out a problem.', Icons.info_outline),
          ]),
        ),
        const SizedBox(height: 14),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Good to know', style: T.h2),
            bullet('CatoCare only knows four classes: Healthy, Flea Allergy, Ringworm and Scabies. It cannot recognise other skin conditions.', Icons.pets_outlined),
            bullet('Ringworm and scabies can spread to other animals and to people. Wash your hands after handling your cat.', Icons.pets_outlined),
            bullet('If your cat is in pain, bleeding, very tired or not eating, see a vet promptly, whatever the result says.', Icons.local_hospital_outlined),
          ]),
        ),
        const SizedBox(height: 14),
        const Text("Decision-support only. It does not replace a veterinarian's diagnosis.", style: T.small),
      ]),
    );
  }
}
