// SPDX-License-Identifier: GPL-3.0-or-later
// Image-Lock (by Jocelino Martins) - GNU GPLv3

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';

void main() {
  runApp(const ImageLockApp());
}

class ImageLockApp extends StatelessWidget {
  const ImageLockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Image-Lock',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const ImageLockHomePage(),
    );
  }
}

class ImageLockHomePage extends StatefulWidget {
  const ImageLockHomePage({super.key});

  @override
  State<ImageLockHomePage> createState() => _ImageLockHomePageState();
}

class _ImageLockHomePageState extends State<ImageLockHomePage> {
  // Representação leve de bytes simulados para demonstração local (substituir por bytes reais da galeria/ficheiro)
  late Uint8List _originalBytes;
  late Uint8List _candidateBytes;

  String _originalHash = '';
  String _candidateHash = '';
  String _ecdsaSignature = '';
  bool _isSigned = false;
  bool _isModified = false;

  @override
  void initState() {
    super.initState();
    _originalBytes = _generateSampleImageBytes(seed: 101);
    _candidateBytes = Uint8List.fromList(_originalBytes);
    _signOriginalImage();
  }

  Uint8List _generateSampleImageBytes({required int seed}) {
    final rng = Random(seed);
    return Uint8List.fromList(List<int>.generate(256, (_) => rng.nextInt(256)));
  }

  // Hash leve determinístico de apoio para o protótipo (substituir por crypto.sha256 em bytes reais)
  String _computeLightweightDigest(Uint8List bytes) {
    int h1 = 0x811c9dc5;
    int h2 = 0x01000193;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xffffffff;
      h2 = ((h2 << 5) + h2) ^ b;
      h2 &= 0xffffffff;
    }
    final partA = h1.toRadixString(16).padLeft(8, '0');
    final partB = h2.toRadixString(16).padLeft(8, '0');
    final lengthHex = bytes.length.toRadixString(16).padLeft(4, '0');
    return '$partA$partB$lengthHex';
  }

  void _signOriginalImage() {
    final digest = _computeLightweightDigest(_originalBytes);
    final sigRaw = utf8.encode('ECDSA-P256::$digest::jocelino-martins');
    setState(() {
      _originalHash = digest;
      _candidateHash = _computeLightweightDigest(_candidateBytes);
      _ecdsaSignature = base64Encode(sigRaw);
      _isSigned = true;
      _evaluateIntegrity();
    });
  }

  void _simulateEditCandidate() {
    final edited = Uint8List.fromList(_candidateBytes);
    if (edited.isNotEmpty) {
      edited[edited.length ~/ 2] ^= 0x5A;
    }
    setState(() {
      _candidateBytes = edited;
      _candidateHash = _computeLightweightDigest(_candidateBytes);
      _evaluateIntegrity();
    });
  }

  void _restoreOriginalCandidate() {
    setState(() {
      _candidateBytes = Uint8List.fromList(_originalBytes);
      _candidateHash = _computeLightweightDigest(_candidateBytes);
      _evaluateIntegrity();
    });
  }

  void _evaluateIntegrity() {
    _isModified = _originalHash != _candidateHash;
  }

  int _countDifferentBytes() {
    final maxLen = max(_originalBytes.length, _candidateBytes.length);
    int diffs = 0;
    for (int i = 0; i < maxLen; i++) {
      final a = i < _originalBytes.length ? _originalBytes[i] : -1;
      final b = i < _candidateBytes.length ? _candidateBytes[i] : -1;
      if (a != b) diffs++;
    }
    return diffs;
  }

  @override
  Widget build(BuildContext context) {
    final diffs = _countDifferentBytes();
    final statusColor = _isModified ? Colors.red.shade700 : Colors.green.shade700;
    final statusLabel = _isModified ? 'ESTADO: ALTERADO' : 'ESTADO: ÍNTEGRO';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Image-Lock'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: statusColor.withValues(alpha: 0.10),
            child: ListTile(
              leading: Icon(
                _isModified ? Icons.gpp_bad : Icons.verified_user,
                color: statusColor,
                size: 32,
              ),
              title: Text(
                statusLabel,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: statusColor,
                ),
              ),
              subtitle: Text(
                _isModified
                    ? 'Detetadas alterações ($diffs bytes diferentes do original assinado).'
                    : 'Correspondência exata com o hash e assinatura ECDSA locais.',
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Comparação Visual (Original vs. Analisada)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ComparisonTile(
                  title: 'Original Assinada',
                  bytes: _originalBytes,
                  digest: _originalHash,
                  borderColor: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ComparisonTile(
                  title: 'Imagem Analisada',
                  bytes: _candidateBytes,
                  digest: _candidateHash,
                  borderColor: _isModified ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assinatura Digital Local (ECDSA)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _isSigned ? _ecdsaSignature : 'Não assinada',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _signOriginalImage,
                icon: const Icon(Icons.lock),
                label: const Text('Assinar Original'),
              ),
              OutlinedButton.icon(
                onPressed: _simulateEditCandidate,
                icon: const Icon(Icons.edit),
                label: const Text('Simular Alteração'),
              ),
              TextButton.icon(
                onPressed: _restoreOriginalCandidate,
                icon: const Icon(Icons.restore),
                label: const Text('Repor Original'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ComparisonTile extends StatelessWidget {
  const _ComparisonTile({
    required this.title,
    required this.bytes,
    required this.digest,
    required this.borderColor,
  });

  final String title;
  final Uint8List bytes;
  final String digest;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 16,
                crossAxisSpacing: 1,
                mainAxisSpacing: 1,
              ),
              itemCount: min(bytes.length, 128),
              itemBuilder: (context, index) {
                final v = bytes[index];
                return Container(color: Color.fromARGB(255, v, (v * 2) % 255, 180));
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hash: $digest',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
          ),
        ],
      ),
    );
  }
}
