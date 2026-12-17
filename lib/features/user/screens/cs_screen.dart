import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/service_locator.dart';
import '../../auth/services/auth_service.dart'; 

class CsScreen extends StatefulWidget {
  const CsScreen({super.key});

  @override
  State<CsScreen> createState() => _CsScreenState();
}

class _CsScreenState extends State<CsScreen> {
  late String _userName; 
  final String _adminPhone = '628980562084'; 

  final List<Map<String, dynamic>> _messages = [];

  final List<Map<String, String>> _availableOptions = [
    {'id': 'apa_itu', 'title': 'Apa itu WaterCharger?'},
    {'id': 'cara_beli_pakai', 'title': 'Cara beli dan pakai?'},
    {'id': 'lokasi', 'title': 'Cek lokasi mesin'},
    {'id': 'admin', 'title': 'Bicara dengan Admin'},
  ];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    
    final authService = getIt<AuthService>();
    _userName = authService.currentUser?['name'] ?? 'User';

    _messages.add({
      'text': 'Halo **$_userName**! 👋\nLayanan CS AI kami kembali hadir dengan tampilan favoritmu. Ada yang bisa kami bantu?',
      'isUser': false,
      'isWaBtn': false,
    });
  }

  void _askAi(String id) {
    String question = "";
    String answer = "";
    bool isWaAction = false;

    if (id == 'apa_itu') {
      question = "Apa itu WaterCharger?";
      answer = "WaterCharger adalah sistem isi ulang air pintar berbasis IoT. Kamu bisa beli voucher online dan mengisi air di mesin kami secara otomatis.";
    } else if (id == 'cara_beli_pakai') {
      question = "Gimana cara belinya?";
      answer = "Pilih menu **Beli Air**, bayar via Midtrans, lalu gunakan kode voucher yang muncul di dashboard kamu langsung pada mesin dispenser.";
    } else if (id == 'lokasi') {
      question = "Mesinnya ada di mana saja?";
      answer = "Buka menu **Lokasi** di halaman utama untuk melihat peta lokasi mesin aktif kami.";
    } else if (id == 'admin') {
      question = "Butuh bantuan admin.";
      answer = "Klik tombol di bawah untuk chat WhatsApp admin:";
      isWaAction = true;
    }

    setState(() {
      _availableOptions.removeWhere((opt) => opt['id'] == id);
      _messages.add({'text': question, 'isUser': true, 'isWaBtn': false});
    });

    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _messages.add({'text': answer, 'isUser': false, 'isWaBtn': false});
          if (isWaAction) {
            _messages.add({'text': '', 'isUser': false, 'isWaBtn': true});
          }
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 100,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), 
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFFA855F7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: const Color(0xFF2563EB).withOpacity(0.4),
        leadingWidth: 0,
        leading: const SizedBox(),
        title: Row(
          children: const [
            Icon(Icons.smart_toy, size: 22),
            SizedBox(width: 10),
            Text('Customer Service AI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cancel, size: 24),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                if (msg['isWaBtn'] == true) {
                  return _buildWaButton();
                }
                return _buildChatBubble(msg['text'], msg['isUser']);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
            ),
            child: Column(
              children: _availableOptions.map((opt) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () => _askAi(opt['id']!),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))],
                      ),
                      child: Text(
                        opt['title']!,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isUser) {
    List<TextSpan> textSpans = [];
    text.splitMapJoin(
      RegExp(r'\*\*(.*?)\*\*'),
      onMatch: (m) {
        textSpans.add(TextSpan(text: m.group(1), style: const TextStyle(fontWeight: FontWeight.bold)));
        return '';
      },
      onNonMatch: (n) {
        textSpans.add(TextSpan(text: n));
        return '';
      },
    );

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF2563EB) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: isUser ? const Radius.circular(18) : const Radius.circular(2),
            bottomRight: isUser ? const Radius.circular(2) : const Radius.circular(18),
          ),
          border: isUser ? null : Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2))],
        ),
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 15, height: 1.5, color: isUser ? Colors.white : const Color(0xFF1E293B)),
            children: textSpans,
          ),
        ),
      ),
    );
  }

  Widget _buildWaButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () async {
          final String message = 'Halo Admin WaterCharger, saya butuh bantuan terkait transaksi/layanan.';
          final Uri appUri = Uri.parse('whatsapp://send?phone=$_adminPhone&text=${Uri.encodeComponent(message)}');
          final Uri webUri = Uri.parse('https://wa.me/$_adminPhone?text=${Uri.encodeComponent(message)}');

          try {
            if (await canLaunchUrl(appUri)) {
              await launchUrl(appUri, mode: LaunchMode.externalApplication);
            } else if (await canLaunchUrl(webUri)) {
              await launchUrl(webUri, mode: LaunchMode.externalApplication);
            } else {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
                );
              }
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
              );
            }
          }
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 15, top: 5),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF25D366), 
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: const Color(0xFF25D366).withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.call, color: Colors.white, size: 18), 
              SizedBox(width: 8),
              Text('Chat WhatsApp Admin', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}