import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../scanner/screens/scanner_screen.dart';
import '../providers/breakdown_report_provider.dart';

class BreakdownReportScreen extends StatefulWidget {
  final String? initialMachineId;

  const BreakdownReportScreen({super.key, this.initialMachineId});

  @override
  State<BreakdownReportScreen> createState() => _BreakdownReportScreenState();
}

class _BreakdownReportScreenState extends State<BreakdownReportScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  late final BreakdownReportProvider _breakdownReportProvider;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _breakdownReportProvider = context.read<BreakdownReportProvider>();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();

    final initialMachineId = widget.initialMachineId;
    if (initialMachineId != null && initialMachineId.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadScannedMachine(initialMachineId);
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _descriptionController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _scanMachineQr() async {
    final result = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const ScannerScreen()));

    if (result != null && result.isNotEmpty) {
      await _loadScannedMachine(result);
    }
  }

  Future<void> _loadScannedMachine(String machineId) async {
    await _breakdownReportProvider.scanMachine(machineId);
    if (mounted) {
      if (_breakdownReportProvider.status ==
          ReportIncidentStatus.equipmentError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_breakdownReportProvider.errorMessage ?? 'error'),
          ),
        );
      }
    }
  }

  Future<void> _submit() async {
    await _breakdownReportProvider.submitReport();
    if (mounted) {
      if (_breakdownReportProvider.status == ReportIncidentStatus.success) {
        _showSuccessPopup();
      } else if (_breakdownReportProvider.status ==
          ReportIncidentStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_breakdownReportProvider.errorMessage ?? 'error'),
          ),
        );
      }
    }
  }

  void _showSuccessPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Checkmark Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF68B342), width: 4),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Color(0xFF68B342),
                    size: 40,
                    weight: 700,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Text(
                'Báo lỗi thành công',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF7F8C8D),
                    height: 1.5,
                  ),
                  children: [
                    TextSpan(text: 'Thiết bị '),
                    TextSpan(
                      text: _breakdownReportProvider.currentMachineId ?? '',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    TextSpan(text: 'sẽ sớm được được phục <3'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Buttons
              OutlinedButton(
                onPressed: () {
                  // Tùy theo logic ứng dụng, có thể navigate hoặc reset
                  _breakdownReportProvider.reset();
                  setState(() {
                    _descriptionController.clear();
                    _otpController.clear();
                  });
                  context.push('home');
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2C3E50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  side: const BorderSide(color: Color(0xFFE0E0E0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text('về trang chủ'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _breakdownReportProvider,
      child: Consumer<BreakdownReportProvider>(
        builder: (context, reportProvider, child) {
          return GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Scaffold(
              backgroundColor: const Color(0xFFF4F6FB),
              body: Stack(
                children: [
                  // Gradient header background
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 220,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF1565C0),
                            Color(0xFF1976D2),
                            Color(0xFF42A5F5),
                          ],
                        ),
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(36),
                          bottomRight: Radius.circular(36),
                        ),
                      ),
                    ),
                  ),

                  // Main content
                  SafeArea(
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Column(
                          children: [
                            // AppBar area
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  // Back button
                                  GestureDetector(
                                    onTap: () {
                                      if (context.canPop()) {
                                        context.pop();
                                      } else {
                                        context.go('/home');
                                      }
                                    },
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(
                                          alpha: 0.2,
                                        ),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withValues(
                                            alpha: 0.4,
                                          ),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_back_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Báo lỗi sự cố',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Incident History button
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Form card
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  24,
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // ─── Machine QR Card ─────────────
                                      _SectionCard(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _SectionLabel(
                                              icon: Icons.warning_amber,
                                              label: 'Thông tin máy gặp sự cố',
                                            ),
                                            const SizedBox(height: 12),
                                            _QrScanButton(
                                              machineCode: reportProvider
                                                  .currentMachineId,
                                              category: reportProvider.category,
                                              family: reportProvider.family,
                                              onTap: _scanMachineQr,
                                            ),
                                          ],
                                        ),
                                      ),

                                      // ─── Submit Button ─────────────────
                                      _SubmitButton(
                                        isLoading:
                                            reportProvider.status ==
                                            ReportIncidentStatus.submitting,
                                        onPressed: _submit,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ), // Scaffold
          ); // GestureDetector return
        }, // Consumer builder
      ), // Consumer
    ); // ChangeNotifierProvider
  }
}

// ─────────────────────────────────────────────
// Reusable Widgets
// ─────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SectionLabel({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF1565C0).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF1565C0), size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ],
    );
  }
}

class _QrScanButton extends StatelessWidget {
  final String? machineCode;
  final String? category;
  final String? family;
  final VoidCallback onTap;

  const _QrScanButton({
    required this.machineCode,
    this.category,
    this.family,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasCode = machineCode != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: hasCode ? const Color(0xFFE8F5E9) : const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: hasCode
                ? const Color(0xFF43A047)
                : const Color(0xFF1976D2).withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: hasCode
                    ? const Color(0xFF43A047).withValues(alpha: 0.15)
                    : const Color(0xFF1565C0).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                hasCode
                    ? Icons.check_circle_outline_rounded
                    : Icons.qr_code_scanner_rounded,
                color: hasCode
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFF1565C0),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasCode ? 'Tên thiết bị' : 'Quét lại mã',
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14,
                      color: hasCode
                          ? const Color(0xFF2E7D32)
                          : const Color(0xFF1565C0),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasCode ? machineCode! : 'tapToScan',
                    style: TextStyle(
                      fontSize: hasCode ? 20 : 12.5,
                      fontWeight: hasCode ? FontWeight.w600 : null,
                      color: hasCode
                          ? const Color(0xFF388E3C)
                          : Colors.grey.shade500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (hasCode && (category != null || family != null))
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        children: [
                          Text(
                            [
                              if (category != null) 'Loại máy: $category',
                            ].join(' - '),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF43A047),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            [if (family != null) 'Nhóm: $family'].join(' - '),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF43A047),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: hasCode
                  ? const Color(0xFF43A047)
                  : const Color(0xFF1976D2).withValues(alpha: 0.5),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomOtpInput extends StatefulWidget {
  final TextEditingController controller;
  const _CustomOtpInput({required this.controller});

  @override
  State<_CustomOtpInput> createState() => _CustomOtpInputState();
}

class _CustomOtpInputState extends State<_CustomOtpInput> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _focusNode.requestFocus();
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Hiển thị các ô vuông
          AnimatedBuilder(
            animation: Listenable.merge([widget.controller, _focusNode]),
            builder: (context, child) {
              final text = widget.controller.text;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (index) {
                  final char = index < text.length ? text[index] : '';
                  final isFocused = _focusNode.hasFocus && index == text.length;
                  final isFilled = index < text.length;

                  return Container(
                    width: 46,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FE),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isFocused
                            ? const Color(0xFF1976D2)
                            : (isFilled
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade200),
                        width: isFocused ? 2 : 1,
                      ),
                    ),
                    child: Text(
                      char,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          // TextFormField ẩn bên dưới để nhận phím
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextFormField(
                controller: widget.controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autofocus: false,
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onPressed;

  const _SubmitButton({required this.isLoading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 56,
        decoration: BoxDecoration(
          gradient: isLoading
              ? const LinearGradient(
                  colors: [Color(0xFF90A4AE), Color(0xFFB0BEC5)],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF1976D2),
                    Color(0xFF42A5F5),
                  ],
                ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isLoading
              ? []
              : [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Gửi báo cáo',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
