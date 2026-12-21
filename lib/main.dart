import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'classifier.dart';
import 'disease_info.dart';
import 'report.dart';
import 'vet.dart';

const kDark = Color(0xFF2B2233);
const kCream = Color(0xFFFFF4E2);
const kOrange = Color(0xFFF08A24);
const kMuted = Color(0xFF6B5E73);

void main() => runApp(const CatoCareApp());

class CatoCareApp extends StatelessWidget {
  const CatoCareApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CatoCare',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: kCream,
          colorScheme: ColorScheme.fromSeed(seedColor: kOrange, surface: kCream),
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 16),
            RichText(
              text: const TextSpan(style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: kDark), children: [
                TextSpan(text: 'Cato'),
                TextSpan(text: 'Care', style: TextStyle(color: Color(0xFFC96A0C))),
              ]),
            ),
            const Text('CAT SKIN DISEASE SCREENING SUPPORT',
                style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700, color: kMuted)),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: kDark, borderRadius: BorderRadius.circular(28)),
              child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("Check your cat's skin", style: TextStyle(color: kCream, fontSize: 26, fontWeight: FontWeight.w700)),
                SizedBox(height: 10),
                Text('Take a clear photo of the affected area. CatoCare suggests the most likely condition among four classes: Healthy, Flea Allergy, Ringworm and Scabies.',
                    style: TextStyle(color: Color(0xFFEADFD0), fontSize: 15, height: 1.4)),
              ]),
            ),
            const Spacer(),
            _bigButton(context, 'Take photo', Icons.photo_camera_outlined, ImageSource.camera, filled: true),
            const SizedBox(height: 12),
            _bigButton(context, 'Choose from gallery', Icons.photo_library_outlined, ImageSource.gallery, filled: false),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: kDark, minimumSize: const Size.fromHeight(48)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DiseaseInfoPage())),
                  icon: const Icon(Icons.menu_book_outlined),
                  label: const Text('Disease info', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              Expanded(
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: kDark, minimumSize: const Size.fromHeight(48)),
                  onPressed: () => openNearbyVets(context),
                  icon: const Icon(Icons.local_hospital_outlined),
                  label: const Text('Nearby vet', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            const Center(
              child: Text("Decision-support only. It does not replace a veterinarian's diagnosis.",
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: kMuted)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _bigButton(BuildContext context, String label, IconData icon, ImageSource src, {required bool filled}) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: filled
          ? FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: kOrange, foregroundColor: kDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              onPressed: () => _pick(context, src),
              icon: Icon(icon),
              label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))
          : OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: kDark, side: const BorderSide(color: kDark, width: 2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
              onPressed: () => _pick(context, src),
              icon: Icon(icon),
              label: Text(label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
    );
  }

  Future<void> _pick(BuildContext context, ImageSource src) async {
    final x = await ImagePicker().pickImage(source: src, maxWidth: 1600);
    if (x == null || !context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PreviewPage(file: File(x.path))));
  }
}

class PreviewPage extends StatefulWidget {
  final File file;
  const PreviewPage({super.key, required this.file});
  @override
  State<PreviewPage> createState() => _PreviewPageState();
}

class _PreviewPageState extends State<PreviewPage> {
  static const locs = ['Face / ears', 'Neck', 'Back', 'Tail base', 'Legs', 'Belly'];
  String? loc;
  bool busy = false;

  Future<void> _analyse() async {
    setState(() => busy = true);
    try {
      final c = Classifier();
      await c.load();
      final pred = await c.predict(widget.file);
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (_) => ResultPage(file: widget.file, pred: pred, loc: loc)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your cat's photo"), backgroundColor: kCream),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        ClipRRect(borderRadius: BorderRadius.circular(24), child: Image.file(widget.file, height: 260, fit: BoxFit.cover)),
        const SizedBox(height: 16),
        const Text('Where is the affected area? (optional)', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const Text('Used only for a hint. It never changes the prediction.', style: TextStyle(color: kMuted, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in locs)
            ChoiceChip(label: Text(l), selected: loc == l, onSelected: (_) => setState(() => loc = loc == l ? null : l)),
        ]),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kOrange, foregroundColor: kDark, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
            onPressed: busy ? null : _analyse,
            child: busy
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: kDark))
                : const Text('Analyse photo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }
}

class ResultPage extends StatelessWidget {
  final File file;
  final Prediction pred;
  final String? loc;
  const ResultPage({super.key, required this.file, required this.pred, this.loc});

  @override
  Widget build(BuildContext context) {
    final r = pred.ranked;
    final top = r[0];
    String pct(double v) => '${(v * 100).round()}%';

    Widget warn(String text) => Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFFFDE7C6), border: Border.all(color: kDark, width: 2), borderRadius: BorderRadius.circular(16)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.warning_amber_rounded, color: kDark),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Result'), backgroundColor: kCream),
      body: ListView(padding: const EdgeInsets.all(24), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: kDark, borderRadius: BorderRadius.circular(24)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('MOST LIKELY', style: TextStyle(color: Color(0xFFF6D9B0), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1)),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(top.key, style: const TextStyle(color: kCream, fontSize: 30, fontWeight: FontWeight.w800)),
              Text(pct(top.value), style: const TextStyle(color: Color(0xFFF6B15C), fontSize: 26, fontWeight: FontWeight.w700)),
            ]),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('All classes', style: TextStyle(fontWeight: FontWeight.w700)),
            for (var i = 0; i < r.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(r[i].key, style: TextStyle(fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w400)),
                    Text(pct(r[i].value), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(value: r[i].value.clamp(0.0, 1.0), minHeight: 10, backgroundColor: const Color(0xFFF3E6D3), color: i == 0 ? kOrange : const Color(0xFFB9A9C4)),
                  ),
                ]),
              ),
          ]),
        ),
        for (final w in pred.warnings) warn(w),
        if (loc != null)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Text('Body location: you marked ${loc!.toLowerCase()}. This is a hint only and does not change the prediction.'),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text('CatoCare is decision-support only. Please see a veterinarian for a diagnosis and treatment.', style: TextStyle(fontSize: 12.5, color: kMuted, height: 1.45)),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: kOrange, foregroundColor: kDark, minimumSize: const Size.fromHeight(52)),
          onPressed: () async {
            try {
              await shareReport(photo: file, pred: pred, loc: loc);
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Report failed: $e')));
            }
          },
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Save / share report (PDF)', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: kDark, side: const BorderSide(color: kDark, width: 2), minimumSize: const Size.fromHeight(52)),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiseaseInfoPage(highlight: top.key))),
          icon: const Icon(Icons.menu_book_outlined),
          label: Text('About ${top.key}', style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: kDark, side: const BorderSide(color: kDark, width: 2), minimumSize: const Size.fromHeight(52)),
          onPressed: () => openNearbyVets(context),
          icon: const Icon(Icons.local_hospital_outlined),
          label: const Text('Find nearby vet clinic', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 8),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: kDark, minimumSize: const Size.fromHeight(48)),
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('New photo', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}
