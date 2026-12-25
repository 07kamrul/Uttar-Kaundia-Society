import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/utils/capture_image.dart';
import '../../../../shared/utils/data_url.dart';
import '../../domain/member_entities.dart';
import '../id_card_text.dart';

/// The card is drawn at one fixed size and scaled as a whole, so the screen and
/// the stored picture are the same card (CR80 proportions).
const idCardSize = Size(1010, 640);
const _sheetGap = 32.0;

/// 2x is print quality at CR80.
const _exportScale = 2.0;

/// Print palette, the same in light and dark mode.
abstract final class _Ink {
  static const green900 = Color(0xFF001F11);
  static const green700 = Color(0xFF00331E);
  static const gold = Color(0xFF8A6D2B);
  static const goldLight = Color(0xFFE6CF94);
  static const cream = Color(0xFFF3F4F0);
  static const chip = Color(0xFFE5EDE1);
  static const ink = Color(0xFF191C1A);
  static const inkSoft = Color(0xFF414943);
  static const line = Color(0xFFC0C9C1);
}

TextStyle _style(double size, Color color, [FontWeight weight = FontWeight.w600]) =>
    TextStyle(fontSize: size, color: color, fontWeight: weight, height: 1.3);

/// Renders the sheet under [boundaryKey] once all its pictures are loaded.
Future<List<int>> captureIdCard(GlobalKey boundaryKey) => captureBoundary(boundaryKey, scale: _exportScale);

/// Both faces below each other: the downloadable picture.
class IdCardSheet extends StatelessWidget {
  const IdCardSheet({super.key, required this.boundaryKey, required this.profile});

  final GlobalKey boundaryKey;
  final MemberProfile profile;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        key: boundaryKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          IdCardFront(profile: profile),
          const SizedBox(height: _sheetGap),
          IdCardBack(profile: profile),
        ]),
      );
}

class IdCardFront extends StatelessWidget {
  const IdCardFront({super.key, required this.profile});

  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = _lang(context);
    return _CardFrame(
      header: Row(children: [
        const CircleAvatar(
          radius: 38,
          backgroundColor: _Ink.cream,
          child: ClipOval(child: Image(image: AssetImage('assets/images/logo.jpeg'), width: 68, height: 68)),
        ),
        const SizedBox(width: 22),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Line(l10n.idCardSocietyName, _style(31, _Ink.cream, FontWeight.w700)),
              _Line(l10n.idCardSocietyOrg, _style(18, _Ink.goldLight)),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _Pill(l10n.idCardCardTitleEn.toUpperCase()),
      ]),
      body: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Photo(profile: profile),
        const SizedBox(width: 36),
        Expanded(child: _FrontDetails(profile: profile, lang: lang)),
      ]),
      footer: Row(children: [
        Expanded(child: _Line(l10n.idCardFooter, _style(20, _Ink.cream))),
        Text(l10n.idCardVerify, style: _style(20, _Ink.cream, FontWeight.w400)),
      ]),
    );
  }
}

class _FrontDetails extends StatelessWidget {
  const _FrontDetails({required this.profile, required this.lang});

  final MemberProfile profile;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        idCardOr(p.fullName),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: _style(38, _Ink.green900, FontWeight.w700),
      ),
      _Line(p.memberId, _style(32, _Ink.green700, FontWeight.w700)),
      const SizedBox(height: 6),
      DecoratedBox(
        decoration: BoxDecoration(color: _Ink.chip, borderRadius: BorderRadius.circular(99)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
          child: Text(idCardStatus(l10n, p.status), style: _style(22, _Ink.green700, FontWeight.w700)),
        ),
      ),
      const Spacer(),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: Column(children: [
            Row(children: [
              Expanded(child: _Fact(l10n.idCardDob, idCardDate(p.dob))),
              const SizedBox(width: 20),
              Expanded(child: _Fact(l10n.idCardNid, idCardOr(p.nid))),
            ]),
            const SizedBox(height: 14),
            _Fact(l10n.idCardMobile, idCardPhone(p.mobile, lang)),
            const SizedBox(height: 14),
            _Fact(l10n.idCardAddress, idCardShortAddress(p)),
          ]),
        ),
        const SizedBox(width: 20),
        DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _Ink.line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: QrImageView(
            data: idCardQrData(p),
            size: 172,
            padding: const EdgeInsets.all(8),
            errorCorrectionLevel: QrErrorCorrectLevel.M,
            semanticsLabel: l10n.idCardQrAlt,
          ),
        ),
      ]),
    ]);
  }
}

class IdCardBack extends StatelessWidget {
  const IdCardBack({super.key, required this.profile});

  final MemberProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = _lang(context);
    final p = profile;
    return _CardFrame(
      header: Row(children: [
        Expanded(child: _Line(l10n.idCardBackTitle, _style(31, _Ink.cream, FontWeight.w700))),
        const SizedBox(width: 16),
        Text(p.memberId, style: _style(24, _Ink.goldLight, FontWeight.w700)),
      ]),
      body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Section(l10n.idCardSectionPersonal, [
              _Pair(l10n.idCardFather, idCardOr(p.fatherOrHusband)),
              _Pair(l10n.idCardNid, idCardOr(p.nid)),
            ]),
            _Section(l10n.idCardSectionContact, [
              _Pair(l10n.idCardMobile, idCardPhone(p.mobile, lang)),
              _Pair(l10n.idCardEmergency, idCardEmergency(p, lang)),
            ]),
            const Spacer(),
            const Divider(color: _Ink.line, height: 14),
            Text(
              l10n.idCardTerms,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: _style(15, _Ink.inkSoft, FontWeight.w400),
            ),
          ]),
        ),
        const SizedBox(width: 44),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Section(l10n.idCardSectionMembership, [
              _Pair(l10n.idCardIssuedOn, idCardDate(p.submissionDate)),
              _Pair(l10n.idCardReceiptNo, idCardOr(p.receiptNo)),
            ]),
            _Section(l10n.idCardAddress, [
              Text(
                idCardFullAddress(p),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: _style(22, _Ink.ink),
              ),
            ]),
            const Spacer(),
            _Signature(dataUrl: p.memberSignature),
          ]),
        ),
      ]),
      footer: _Line(l10n.idCardFooter, _style(20, _Ink.cream)),
    );
  }
}

String _lang(BuildContext context) => Localizations.localeOf(context).languageCode == 'bn' ? 'bn' : 'en';

/// Header band, body and footer band. Text ignores the phone's text size: the
/// card is a picture that is scaled as a whole.
class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.header, required this.body, required this.footer});

  final Widget header;
  final Widget body;
  final Widget footer;

  static const _side = EdgeInsets.symmetric(horizontal: 36);

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: idCardSize.width,
        height: idCardSize.height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            height: 114,
            padding: _side,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [_Ink.green900, _Ink.green700]),
              border: Border(bottom: BorderSide(color: _Ink.gold, width: 5)),
            ),
            child: header,
          ),
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              const _Watermark(),
              Padding(padding: const EdgeInsets.fromLTRB(36, 24, 36, 20), child: body),
            ]),
          ),
          Container(
            height: 50,
            padding: _side,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: _Ink.green900,
              border: Border(top: BorderSide(color: _Ink.gold, width: 4)),
            ),
            child: footer,
          ),
        ]),
      ),
    );
  }
}

/// Faint society name across the card.
class _Watermark extends StatelessWidget {
  const _Watermark();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Center(
          child: Transform.rotate(
            angle: -0.22,
            // Opacity on the whole text: see-through letters would show seams
            // where Bengali glyphs overlap.
            child: Opacity(
              opacity: 0.05,
              child: Text(
                AppLocalizations.of(context).idCardSocietyName,
                maxLines: 1,
                style: _style(64, _Ink.green900, FontWeight.w700),
              ),
            ),
          ),
        ),
      );
}

class _Photo extends StatelessWidget {
  const _Photo({required this.profile});

  final MemberProfile profile;

  static const _size = Size(196, 236);

  @override
  Widget build(BuildContext context) {
    final name = profile.fullName.trim();
    final initial = Center(
      child: Text(name.isEmpty ? 'স' : name.characters.first, style: _style(92, _Ink.green700, FontWeight.w700)),
    );
    return Container(
      width: _size.width,
      height: _size.height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: _Ink.cream, borderRadius: BorderRadius.circular(14)),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: _Ink.line, width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: profile.memberPhotoUrl.isEmpty
          ? initial
          : Image.network(
              profile.memberPhotoUrl,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, __, ___) => initial,
            ),
    );
  }
}

class _Signature extends StatelessWidget {
  const _Signature({required this.dataUrl});

  final String? dataUrl;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = imageDataUrlBytes(dataUrl);
    return Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      if (bytes != null)
        Image.memory(
          bytes,
          height: 64,
          width: 200,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      const SizedBox(width: 260, child: Divider(color: _Ink.line, height: 12, thickness: 2)),
      SizedBox(
        width: 260,
        child: Text(
          AppLocalizations.of(context).idCardAuthority,
          textAlign: TextAlign.center,
          style: _style(18, _Ink.inkSoft),
        ),
      ),
    ]);
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) =>
      Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        decoration: BoxDecoration(
          border: Border.all(color: _Ink.goldLight.withValues(alpha: 0.5), width: 1.5),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(text, style: _style(17, _Ink.cream, FontWeight.w700)),
      );
}

/// Label above a value, with the gold bar of the printed card.
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.only(left: 14),
        decoration: const BoxDecoration(border: Border(left: BorderSide(color: _Ink.gold, width: 4))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Line(label, _style(17, _Ink.gold, FontWeight.w700)),
          _Line(value, _style(23, _Ink.ink)),
        ]),
      );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Line(title, _style(18, _Ink.gold, FontWeight.w700)),
          const SizedBox(height: 2),
          ...children,
        ]),
      );
}

class _Pair extends StatelessWidget {
  const _Pair(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: _style(21, _Ink.inkSoft, FontWeight.w400)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: _style(21, _Ink.ink),
          ),
        ),
      ]);
}
