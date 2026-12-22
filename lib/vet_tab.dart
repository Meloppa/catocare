import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'clinics.dart';
import 'theme.dart';
import 'vet.dart';

enum _S { idle, loading, ready, error }

class VetTab extends StatefulWidget {
  const VetTab({super.key});
  @override
  State<VetTab> createState() => _VetTabState();
}

class _VetTabState extends State<VetTab> {
  _S s = _S.idle;
  String? err;
  bool needSettings = false;
  Position? pos;
  List<Clinic> clinics = [];

  Future<void> _load() async {
    setState(() {
      s = _S.loading;
      err = null;
    });
    try {
      final p = await ClinicService.locate();
      final list = await ClinicService.nearby(p);
      if (!mounted) return;
      setState(() {
        pos = p;
        clinics = list;
        s = _S.ready;
      });
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() {
        s = _S.error;
        err = e.message;
        needSettings = e.openSettings;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        s = _S.error;
        err = 'Could not load clinics. Check your internet connection and try again.';
        needSettings = false;
      });
    }
  }

  Future<void> _openClinic(Clinic c) async {
    final name = Uri.encodeComponent(c.name);
    final geo = Uri.parse('geo:${c.lat},${c.lon}?q=${c.lat},${c.lon}($name)');
    final web = Uri.parse('https://www.google.com/maps/search/?api=1&query=${c.lat},${c.lon}');
    var ok = false;
    try {
      ok = await launchUrl(geo, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok) {
      try {
        ok = await launchUrl(web, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
    if (!ok && mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open a maps app.')));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(kPad, 16, kPad, 24), children: [
        const Text('Nearby Vet', style: T.h1),
        const SizedBox(height: 10),
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: C.lavender, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.location_on_outlined, color: C.purple, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Text('Find a veterinary clinic around your current location.', style: T.title)),
        ]),
        const SizedBox(height: 16),
        _mapArea(),
        const SizedBox(height: 16),
        if (s == _S.ready) ..._results(),
        if (s == _S.error) _errorCard(),
        const SizedBox(height: 4),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: C.lavender, foregroundColor: C.deep),
          onPressed: () => openNearbyVets(context),
          icon: const Icon(Icons.map_outlined),
          label: const Text('View on Map'),
        ),
        const SizedBox(height: 16),
        const CardBox(
          color: C.lavenderSoft,
          padding: EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.lock_outline, color: C.purple, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Your location is used only to find clinics near you and is not stored by CatoCare. Your position is sent to the OpenStreetMap Overpass service to search for clinics, and the map tiles come from OpenStreetMap. Clinic data comes from OpenStreetMap contributors and may be incomplete. Ratings and opening hours are not available.',
                style: T.small,
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _mapArea() {
    if (s == _S.ready && pos != null) return _MapPreview(pos: pos!, clinics: clinics);
    return Container(
      height: 220,
      decoration: BoxDecoration(color: C.lavender, borderRadius: BorderRadius.circular(kRadius + 2)),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: s == _S.loading
          ? const Column(mainAxisSize: MainAxisSize.min, children: [
              CircularProgressIndicator(),
              SizedBox(height: 14),
              Text('Finding clinics near you…', style: T.body),
            ])
          : Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.map_outlined, color: C.purple, size: 40),
              const SizedBox(height: 10),
              Text('Allow location to see a map and clinics near you.', textAlign: TextAlign.center, style: T.body.copyWith(fontSize: 14.5)),
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _load,
                icon: const Icon(Icons.my_location),
                label: const Text('Find clinics near me'),
              ),
            ]),
    );
  }

  List<Widget> _results() {
    return [
      Row(children: [
        Expanded(child: Text(clinics.isEmpty ? 'No clinics found' : 'Clinics near you (${clinics.length})', style: T.h2)),
        IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh, color: C.deep)),
      ]),
      if (clinics.isEmpty)
        const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: Text('OpenStreetMap lists no veterinary clinics within 25 km of you. Try View on Map, which searches Google Maps instead.', style: T.small),
        ),
      for (final c in clinics)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Material(
            color: C.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius), side: const BorderSide(color: C.line)),
            child: InkWell(
              customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
              onTap: () => _openClinic(c),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: C.lavenderSoft, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.local_hospital_outlined, color: C.purple, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.name, style: T.title),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.near_me_outlined, size: 14, color: C.muted),
                        const SizedBox(width: 4),
                        Text(c.distanceLabel, style: T.small),
                      ]),
                      if (c.address != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(c.address!, style: T.small)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right, color: C.deep),
                ]),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _errorCard() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: C.warnBg, border: Border.all(color: C.warnLine), borderRadius: BorderRadius.circular(kRadius)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.warning_amber_rounded, color: C.deep, size: 22),
            const SizedBox(width: 10),
            Expanded(child: Text(err ?? 'Something went wrong.', style: T.body.copyWith(fontSize: 14))),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: _load, child: const Text('Try again')),
            if (needSettings) ...[
              const SizedBox(width: 10),
              OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)), onPressed: Geolocator.openAppSettings, child: const Text('Open settings')),
            ],
          ]),
        ]),
      ),
    );
  }
}

class _MapPreview extends StatelessWidget {
  final Position pos;
  final List<Clinic> clinics;
  const _MapPreview({required this.pos, required this.clinics});

  @override
  Widget build(BuildContext context) {
    final me = LatLng(pos.latitude, pos.longitude);
    final pts = [me, ...clinics.take(6).map((c) => LatLng(c.lat, c.lon))];
    final options = pts.length > 1
        ? MapOptions(
            initialCameraFit: CameraFit.coordinates(coordinates: pts, padding: const EdgeInsets.all(40), maxZoom: 16),
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
          )
        : MapOptions(initialCenter: me, initialZoom: 14, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none));
    return ClipRRect(
      borderRadius: BorderRadius.circular(kRadius + 2),
      child: SizedBox(
        height: 240,
        child: Stack(children: [
          FlutterMap(
            options: options,
            children: [
              TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.catocare.catocare'),
              MarkerLayer(markers: [
                for (final c in clinics.take(6))
                  Marker(point: LatLng(c.lat, c.lon), width: 40, height: 40, alignment: Alignment.topCenter, child: const Icon(Icons.location_on, color: C.purple, size: 36)),
                Marker(
                  point: me,
                  width: 26,
                  height: 26,
                  child: Container(
                    decoration: BoxDecoration(color: C.deep, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                  ),
                ),
              ]),
              const RichAttributionWidget(attributions: [TextSourceAttribution('© OpenStreetMap contributors')]),
            ],
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: C.line)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.navigation, size: 14, color: C.deep),
                SizedBox(width: 4),
                Text('You are here', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: C.deep)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
