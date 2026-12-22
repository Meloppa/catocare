import 'dart:io';
import 'package:flutter/material.dart';
import 'classifier.dart';
import 'disease_info.dart';
import 'report.dart';
import 'theme.dart';
import 'vet.dart';

// ---------------------------------------------------------------- PREVIEW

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
      appBar: AppBar(title: const Text("Your cat's photo")),
      body: ListView(padding: const EdgeInsets.fromLTRB(kPad, 8, kPad, 24), children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(kRadius + 2),
          child: Image.file(widget.file, height: 290, width: double.infinity, fit: BoxFit.cover),
        ),
        const SizedBox(height: 22),
        const Text('Where is the affected area?', style: T.h2),
        const SizedBox(height: 4),
        const Text('Optional. Used only for a hint, it never changes the prediction.', style: T.small),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final l in locs)
            ChoiceChip(label: Text(l), selected: loc == l, showCheckmark: false, onSelected: (_) => setState(() => loc = loc == l ? null : l)),
        ]),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: busy ? null : _analyse,
          child: busy
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3, color: C.cream))
              : const Text('Analyse photo'),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------- RESULT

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
          decoration: BoxDecoration(color: C.warnBg, border: Border.all(color: C.warnLine), borderRadius: BorderRadius.circular(kRadius)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.warning_amber_rounded, color: C.deep, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: T.body.copyWith(fontSize: 14))),
          ]),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: ListView(padding: const EdgeInsets.fromLTRB(kPad, 4, kPad, 24), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: C.deep, borderRadius: BorderRadius.circular(kRadius + 2)),
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(file, width: 72, height: 72, fit: BoxFit.cover)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MOST LIKELY', style: TextStyle(color: C.lilac, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
                const SizedBox(height: 4),
                Text(top.key, style: const TextStyle(color: C.cream, fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -0.3)),
              ]),
            ),
            Text(pct(top.value), style: const TextStyle(color: Color(0xFFD9C2F0), fontSize: 26, fontWeight: FontWeight.w800)),
          ]),
        ),
        const SizedBox(height: 12),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Confidence for all classes', style: T.title),
            for (var i = 0; i < r.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Column(children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(r[i].key, style: T.body.copyWith(fontWeight: i == 0 ? FontWeight.w800 : FontWeight.w500)),
                    Text('${(r[i].value * 100).toStringAsFixed(1)}%', style: T.body.copyWith(fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(value: r[i].value.clamp(0.0, 1.0), minHeight: 8, backgroundColor: C.track, color: i == 0 ? C.deep : C.lilac),
                  ),
                ]),
              ),
          ]),
        ),
        for (final w in pred.warnings) warn(w),
        if (loc != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: CardBox(
              padding: const EdgeInsets.all(14),
              child: Text('Body location: you marked ${loc!.toLowerCase()}. This is a hint only and does not change the prediction.', style: T.body.copyWith(fontSize: 14)),
            ),
          ),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 2),
          child: Text('CatoCare is decision-support only. Please see a veterinarian for a diagnosis and treatment.', style: T.small),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () async {
            try {
              await shareReport(photo: file, pred: pred, loc: loc);
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Report failed: $e')));
            }
          },
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Save / share report (PDF)'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiseaseInfoPage(highlight: top.key))),
          icon: const Icon(Icons.menu_book_outlined),
          label: Text('About ${top.key}'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => openNearbyVets(context),
          icon: const Icon(Icons.location_on_outlined),
          label: const Text('Find nearby vet clinic'),
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
          child: const Text('New photo'),
        ),
      ]),
    );
  }
}
