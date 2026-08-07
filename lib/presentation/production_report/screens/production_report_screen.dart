import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/number_formatter.dart';
import '../../../domain/entities/work_order_entity.dart';
import '../providers/work_order_provider.dart';
import '../providers/production_report_provider.dart';
import '../../scanner/screens/scanner_screen.dart';

// ── Design Tokens ────────────────────────────────────────────────────────────
class _AppColors {
  static const primary = Color(0xFF1A73E8);

  static const primaryLight = Color(0xFFE8F0FE);
  static const accent = Color(0xFF34A853);
  static const danger = Color(0xFFEA4335);
  static const warning = Color(0xFFFBBC04);
  static const surface = Color(0xFFFFFFFF);
  static const background = Color(0xFFF1F3F4);
  static const onSurface = Color(0xFF202124);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);
  static const divider = Color(0xFFE8EAED);
  static const cardShadow = Color(0x0D000000);
}

// ── Main Screen ──────────────────────────────────────────────────────────────
class ProductionReportScreen extends StatefulWidget {
  const ProductionReportScreen({super.key});

  @override
  State<ProductionReportScreen> createState() => _ProductionReportScreenState();
}

class _ProductionReportScreenState extends State<ProductionReportScreen>
    with SingleTickerProviderStateMixin {
  // ── State ──────────────────────────────────────────────────────────────────
  WorkOrderEntity? selectedWorkOrder;
  DateTime? selectedDate;
  String? selectedShift = 'Ca ngày';

  bool specCheck = false;
  bool quantityCheck = false;

  final TextEditingController barcodeCtrl = TextEditingController();
  final TextEditingController quantityCtrl = TextEditingController();
  final TextEditingController notesCtrl = TextEditingController();
  final TextEditingController pcsCtrl = TextEditingController();
  final TextEditingController orderQuantityCtnCtrl = TextEditingController();
  final TextEditingController completedCtnCtrl = TextEditingController();
  final TextEditingController blanceCtnCtrl = TextEditingController();
  final TextEditingController orderQuantityPcsCtrl = TextEditingController();
  final TextEditingController completedPcsCtrl = TextEditingController();
  final TextEditingController blancePcsCtrl = TextEditingController();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Đảm bảo state được làm sạch mỗi khi vào lại màn hình này
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ProductionReportProvider>().resetBarcodeState();
      }
    });

    quantityCtrl.addListener(_updatePcsValue);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  void _updatePcsValue() {
    final qty = int.tryParse(quantityCtrl.text) ?? 0;
    final ctnPcs = selectedWorkOrder?.ctnPcs ?? 0;
    pcsCtrl.text = (qty * ctnPcs).toString();
  }

  @override
  void dispose() {
    barcodeCtrl.dispose();
    quantityCtrl
      ..removeListener(_updatePcsValue)
      ..dispose();
    pcsCtrl.dispose();
    orderQuantityCtnCtrl.dispose();
    completedCtnCtrl.dispose();
    blanceCtnCtrl.dispose();
    orderQuantityPcsCtrl.dispose();
    completedPcsCtrl.dispose();
    blancePcsCtrl.dispose();
    notesCtrl.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _openScanner() async {
    if (selectedWorkOrder == null) {
      _showErrorSnackBar('Vui lòng chọn Công đơn trước khi quét mã vạch.');
      return;
    }

    final result = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const ScannerScreen()));
    if (result != null && result.isNotEmpty) {
      barcodeCtrl.text = result;
      if (mounted) {
        context.read<ProductionReportProvider>().checkBarcode(
          selectedWorkOrder?.id,
          result,
        );
      }
    }
  }

  // ── Build UI ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionReportProvider>(
      builder: (context, provider, child) {
        if (provider.submitError != null && provider.submitError!.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorSnackBar(provider.submitError!);
            provider.clearError();
          });
        }

        return Scaffold(
          backgroundColor: _AppColors.background,
          appBar: _buildAppBar(),
          body: FadeTransition(
            opacity: _fadeAnimation,
            child: IgnorePointer(
              ignoring: provider.isSubmitting,
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildMaterialRequestCard(),
                          const SizedBox(height: 5),
                          _buildInputCard(),
                          const SizedBox(height: 5),
                          _buildStatsRow(),
                          const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                  _buildSubmitBar(provider),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ── App Bar ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.bar_chart_rounded,
              color: _AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Báo cáo sản lượng',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 17,
              color: _AppColors.onSurface,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
      centerTitle: true,
      backgroundColor: _AppColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: _AppColors.divider, height: 1),
      ),
    );
  }

  // ── Material Request Card ─────────────────────────────────────────────────
  Widget _buildMaterialRequestCard() {
    final dateStr = (selectedDate ?? DateTime.now())
        .toIso8601String()
        .split('T')
        .first;

    return _SectionCard(
      title: 'Thông tin lệnh sản xuất',
      icon: Icons.assignment_outlined,
      iconColor: _AppColors.primary,
      children: [
        _SelectableRow(
          label: 'Ngày sản xuất',
          value: dateStr,
          icon: Icons.calendar_today_outlined,
          onTap: _showDatePicker,
        ),
        _SelectableRow(
          label: 'Ca làm việc',
          value: selectedShift ?? '',
          emptyHint: 'Chọn ca',
          icon: Icons.schedule_outlined,
          onTap: _showShiftPicker,
        ),
        _SelectableRow(
          label: 'Công đơn',
          value: selectedWorkOrder?.title ?? '',
          emptyHint: 'Nhấn để chọn',
          icon: Icons.list_alt_outlined,
          isBold: true,
          onTap: _showWorkOrderBottomSheet,
        ),
        if (selectedWorkOrder != null) ...[
          _InfoRow(
            label: 'Work OrderL',
            value: selectedWorkOrder?.workOrder ?? '—',
          ),
          _InfoRow(
            label: 'Đơn hàng tuần',
            value: selectedWorkOrder?.demandWk ?? '—',
          ),
          _InfoRow(label: 'Mã hàng', value: selectedWorkOrder?.pcn ?? '—'),
          _InfoRow(
            label: 'Dòng sản phẩm',
            value: selectedWorkOrder?.materialDescription ?? '—',
          ),
          _InfoRow(
            label: 'Đơn vị',
            value: selectedWorkOrder?.ctnPcs.toString() ?? '—',
          ),
          _InfoRow(
            label: 'Khách hàng',
            value: selectedWorkOrder?.client ?? '—',
          ),
        ],
      ],
    );
  }

  void _showShiftPicker() async {
    final shift = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: _AppColors.surface,
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: _AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Chọn ca làm việc',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: _AppColors.onSurface,
                ),
              ),
            ),
            const Divider(),
            for (final s in ['Ca ngày', 'Ca đêm'])
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selectedShift == s
                        ? _AppColors.primaryLight
                        : _AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    s == 'Ca ngày'
                        ? Icons.wb_sunny_outlined
                        : Icons.nights_stay_outlined,
                    color: selectedShift == s
                        ? _AppColors.primary
                        : _AppColors.onSurfaceMedium,
                    size: 20,
                  ),
                ),
                title: Text(
                  s,
                  style: TextStyle(
                    fontWeight: selectedShift == s
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: selectedShift == s
                        ? _AppColors.primary
                        : _AppColors.onSurface,
                  ),
                ),
                trailing: selectedShift == s
                    ? const Icon(
                        Icons.check_circle,
                        color: _AppColors.primary,
                        size: 20,
                      )
                    : null,
                onTap: () => Navigator.pop(context, s),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (shift != null) setState(() => selectedShift = shift);
  }

  void _showDatePicker() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  // ── Input Card ─────────────────────────────────────────────────────────────
  Widget _buildInputCard() {
    return _SectionCard(
      title: 'Nhập thông tin sản xuất',
      icon: Icons.edit_note_outlined,
      iconColor: const Color(0xFF9C27B0),
      children: [
        // Barcode
        _FieldLabel(label: 'Mã vạch thùng (Barcode)'),
        const SizedBox(height: 6),
        _StyledTextField(
          controller: barcodeCtrl,
          readOnly: true,
          hint: 'Nhấn icon để quét mã vạch',
          suffix: _ScanButton(onTap: _openScanner),
        ),
        const SizedBox(height: 12),
        _FieldLabel(label: 'Mã hàng'),
        const SizedBox(height: 6),
        Consumer<ProductionReportProvider>(
          builder: (context, provider, child) {
            if (provider.isCheckingBarcode) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: _AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _AppColors.divider),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Đang kiểm tra mã vạch...',
                      style: TextStyle(
                        color: _AppColors.onSurfaceMedium,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (!provider.isBarcodeValid || provider.pcnOptions.isEmpty) {
              return _StyledTextField(
                controller: TextEditingController(),
                readOnly: true,
                hint: 'Kết quả sau khi quét mã vạch',
              );
            }

            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _AppColors.divider),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: provider.selectedPcn,
                  hint: const Text(
                    'Chọn mã hàng',
                    style: TextStyle(
                      color: _AppColors.onSurfaceMedium,
                      fontSize: 13,
                    ),
                  ),
                  icon: const Icon(
                    Icons.arrow_drop_down,
                    color: _AppColors.onSurfaceMedium,
                  ),
                  items: provider.pcnOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(
                          color: _AppColors.onSurface,
                          fontSize: 14,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    provider.setSelectedPcn(newValue);
                  },
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),

        // Quantity row
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(label: 'Số lượng / thùng'),
                  const SizedBox(height: 6),
                  _StyledTextField(
                    controller: quantityCtrl,
                    hint: 'Nhập số lượng',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FieldLabel(label: 'Số lượng / cây'),
                  const SizedBox(height: 6),
                  _StyledTextField(
                    controller: pcsCtrl,
                    readOnly: true,
                    hint: 'Tự động tính',
                    fillColor: _AppColors.background,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Stats Row (CTN + PCS cards) ───────────────────────────────────────────
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'CTN (Thùng)',
            icon: Icons.inventory_2_outlined,
            iconColor: const Color(0xFF0288D1),
            // orderQty: orderQuantityCtnCtrl.text,
            orderQty: NumberFormatter.format(orderQuantityCtnCtrl.text),
            completed: NumberFormatter.format(completedCtnCtrl.text),
            balance: NumberFormatter.format(blanceCtnCtrl.text),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: _StatCard(
            title: 'PCS (Cây)',
            icon: Icons.layers_outlined,
            iconColor: const Color(0xFF00897B),
            orderQty: NumberFormatter.format(orderQuantityPcsCtrl.text),
            completed: NumberFormatter.format(completedPcsCtrl.text),
            balance: NumberFormatter.format(blancePcsCtrl.text),
          ),
        ),
      ],
    );
  }

  // ── Submit Bar ─────────────────────────────────────────────────────────────
  Widget _buildSubmitBar(ProductionReportProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: _AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SizedBox(
        height: 52,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: provider.isSubmitting ? null : _handleSubmitTap,
          child: provider.isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.send_rounded, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Gửi báo cáo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // ── Submit Logic (two-step: validate → OTP → submit) ─────────────────────
  Future<void> _handleSubmitTap() async {
    FocusScope.of(context).unfocus();

    final provider = context.read<ProductionReportProvider>();

    // Step 1: Validate
    final validationError = provider.validateBeforeOtp(
      workOrderId: selectedWorkOrder?.id,
      workOrderPcn: selectedWorkOrder?.pcn,
      shift: selectedShift,
      cartonBarcode: barcodeCtrl.text.trim(),
      reportedQuantityText: quantityCtrl.text.trim(),
    );

    if (validationError != null) {
      _showErrorSnackBar(validationError);
      return;
    }

    // Step 2: Show OTP dialog
    final otp = await _showOtpDialog();
    if (otp == null) return; // User cancelled

    // Step 3: Submit
    final dateStr = (selectedDate ?? DateTime.now())
        .toIso8601String()
        .split('T')
        .first;

    final success = await provider.submitReport(
      workOrderId: selectedWorkOrder?.id,
      workOrderPcn: selectedWorkOrder?.pcn,
      shift: selectedShift,
      cartonBarcode: barcodeCtrl.text.trim(),
      reportedQuantityText: quantityCtrl.text.trim(),
      reportDate: dateStr,
      otp: otp,
      notes: notesCtrl.text.trim(),
    );

    if (success && mounted) {
      // Show success message
      _showSuccessSnackBar('Báo cáo sản lượng thành công!');
      // Reset form fields
      _resetForm();
      // Navigate back
      Navigator.of(context).pop(true);
    }
  }

  void _resetForm() {
    setState(() {
      selectedWorkOrder = null;
      barcodeCtrl.clear();
      quantityCtrl.clear();
      notesCtrl.clear();
      pcsCtrl.clear();
      orderQuantityCtnCtrl.clear();
      completedCtnCtrl.clear();
      blanceCtnCtrl.clear();
      orderQuantityPcsCtrl.clear();
      completedPcsCtrl.clear();
      blancePcsCtrl.clear();
    });
    context.read<ProductionReportProvider>().resetBarcodeState();
  }

  // ── OTP Dialog ─────────────────────────────────────────────────────────────
  Future<String?> _showOtpDialog() {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _OtpDialog(),
    );
  }

  // ── Work Order Bottom Sheet ────────────────────────────────────────────────
  void _showWorkOrderBottomSheet() {
    // Load work orders with status 'open' for selection in the bottom sheet.
    context.read<WorkOrderProvider>().loadWorkOrders(status: 'open');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WorkOrderBottomSheet(
        selectedWorkOrder: selectedWorkOrder,
        onSelected: (wo) {
          setState(() {
            selectedWorkOrder = wo;
            orderQuantityCtnCtrl.text = wo.orderQuantityCtn.toString();
            completedCtnCtrl.text = wo.completedCtn.toString();
            blanceCtnCtrl.text = wo.balanceCtn.toString();
            orderQuantityPcsCtrl.text = wo.orderPcs.toString();
            completedPcsCtrl.text = wo.completedPcs.toString();
            blancePcsCtrl.text = wo.balancePcs.toString();
          });
          _updatePcsValue();
          context.read<ProductionReportProvider>().resetBarcodeState();
          barcodeCtrl.clear();
        },
      ),
    );
  }

  // ── Snack Bars ─────────────────────────────────────────────────────────────
  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: _AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: _AppColors.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }
}

// ── Section Card ──────────────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: _AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _AppColors.onSurface,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: _AppColors.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Selectable Row (tap to pick) ──────────────────────────────────────────────
class _SelectableRow extends StatelessWidget {
  final String label;
  final String value;
  final String emptyHint;
  final IconData icon;
  final bool isBold;
  final VoidCallback onTap;

  const _SelectableRow({
    required this.label,
    required this.value,
    this.emptyHint = 'Nhấn để chọn',
    required this.icon,
    this.isBold = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = value.isEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _AppColors.background,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, size: 16, color: _AppColors.onSurfaceMedium),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: _AppColors.onSurfaceMedium,
                ),
              ),
            ),
            Flexible(
              child: Text(
                isEmpty ? emptyHint : value,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isBold && !isEmpty
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: isEmpty
                      ? _AppColors.onSurfaceLight
                      : _AppColors.primary,
                  fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: _AppColors.onSurfaceLight,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info Row (read-only display) ───────────────────────────────────────────────
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: _AppColors.onSurfaceMedium,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _AppColors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Field Label ───────────────────────────────────────────────────────────────
class _FieldLabel extends StatelessWidget {
  final String label;

  const _FieldLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: _AppColors.onSurfaceMedium,
        letterSpacing: 0.1,
      ),
    );
  }
}

// ── Styled Text Field ─────────────────────────────────────────────────────────
class _StyledTextField extends StatelessWidget {
  final TextEditingController controller;
  final bool readOnly;
  final String hint;
  final Widget? suffix;
  final Color? fillColor;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _StyledTextField({
    required this.controller,
    this.readOnly = false,
    required this.hint,
    this.suffix,
    this.fillColor,
    this.keyboardType,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      showCursor: !readOnly,
      maxLines: 1,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        fontSize: 14,
        color: _AppColors.onSurface,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: fillColor ?? _AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        hintText: hint,
        hintStyle: const TextStyle(
          color: _AppColors.onSurfaceLight,
          fontSize: 13.5,
          fontStyle: FontStyle.italic,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _AppColors.primary, width: 1.5),
        ),
        suffixIcon: suffix,
      ),
    );
  }
}

// ── Scan Button ───────────────────────────────────────────────────────────────
class _ScanButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ScanButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          margin: const EdgeInsets.all(6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: _AppColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.qr_code_scanner, color: _AppColors.primary, size: 18),
              SizedBox(width: 4),
              Text(
                'Quét',
                style: TextStyle(
                  color: _AppColors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stat Card (CTN / PCS) ─────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final String orderQty;
  final String completed;
  final String balance;

  const _StatCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.orderQty,
    required this.completed,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: _AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _StatItem(
            label: 'Đơn hàng',
            value: orderQty.isEmpty ? '—' : orderQty,
          ),
          const SizedBox(height: 6),
          _StatItem(
            label: 'Đã làm',
            value: completed.isEmpty ? '—' : completed,
            valueColor: _AppColors.accent,
          ),
          const SizedBox(height: 6),
          _StatItem(
            label: 'Còn lại',
            value: balance.isEmpty ? '—' : balance,
            valueColor: _AppColors.warning,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatItem({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: _AppColors.onSurfaceMedium,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? _AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}

// ── OTP Dialog ────────────────────────────────────────────────────────────────
class _OtpDialog extends StatefulWidget {
  const _OtpDialog();

  @override
  State<_OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<_OtpDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocus = FocusNode();

  late final AnimationController _shake;
  late final Animation<double> _shakeAnim;

  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _shakeAnim = Tween<double>(
      begin: 0,
      end: 6,
    ).animate(CurvedAnimation(parent: _shake, curve: Curves.elasticIn));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocus.dispose();
    _shake.dispose();
    super.dispose();
  }

  Future<void> _openOtpApp() async {
    // Use a custom URL scheme to ask the OTP app to generate an OTP.
    // Both Android and iOS should handle a scheme like: myotpapp://generate
    final Uri uri = Uri(scheme: 'myotpapp', host: 'generate');

    try {
      // Check first whether the device can open the URL. On iOS this requires
      // the scheme to be listed in Info.plist under LSApplicationQueriesSchemes.
      final bool canOpen = await canLaunchUrl(uri);
      if (!canOpen) {
        // App not installed or scheme not available — show an error to user.
        if (mounted) _showOpenOtpError();
        return;
      }

      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showOpenOtpError();
      }
    } catch (e) {
      // If anything goes wrong, show a friendly error message.
      if (mounted) {
        _showOpenOtpError();
      }
    }
  }

  Future<void> _pasteOtp() async {
    final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
    final String text = clipboardData?.text ?? '';
    final String digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return;
    }

    _otpController.text = digits.length > 6 ? digits.substring(0, 6) : digits;
  }

  void _showOpenOtpError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Không thể mở app OTP. Vui lòng kiểm tra đã cài đặt chưa.',
        ),
        backgroundColor: _AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  void _onConfirm() {
    final otp = _otpController.text.trim();
    if (otp.length < 6) {
      setState(() => _hasError = true);
      _shake.forward(from: 0);
      return;
    }

    Navigator.of(context).pop(otp);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: _AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.lock_outlined,
                color: _AppColors.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            const Text(
              'Xác thực OTP',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Nhập mã OTP 6 số để xác nhận báo cáo',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _AppColors.onSurfaceMedium),
            ),
            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: _openOtpApp,
              icon: const Icon(Icons.phonelink_lock_outlined),
              label: const Text('Lấy mã OTP'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _AppColors.primary,
                side: const BorderSide(color: _AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 12,
                ),
              ),
            ),
            const SizedBox(height: 16),

            AnimatedBuilder(
              animation: _shakeAnim,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    _shake.isAnimating
                        ? (_shakeAnim.value * ((_shake.value > 0.5) ? -1 : 1))
                        : 0,
                    0,
                  ),
                  child: child,
                );
              },
              child: TextField(
                controller: _otpController,
                focusNode: _otpFocus,
                autofocus: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                maxLength: 6,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: _AppColors.onSurface,
                ),
                decoration: InputDecoration(
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _hasError ? _AppColors.danger : _AppColors.divider,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _hasError
                          ? _AppColors.danger.withValues(alpha: 0.6)
                          : _AppColors.divider,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: _hasError ? _AppColors.danger : _AppColors.primary,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: _hasError
                      ? _AppColors.danger.withValues(alpha: 0.05)
                      : _AppColors.background,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.content_paste),
                    onPressed: _pasteOtp,
                  ),
                ),
                onChanged: (_) {
                  if (_hasError) {
                    setState(() => _hasError = false);
                  }
                },
                onSubmitted: (_) => _onConfirm(),
              ),
            ),

            if (_hasError) ...[
              const SizedBox(height: 8),
              const Text(
                'Vui lòng nhập đủ 6 chữ số',
                style: TextStyle(
                  fontSize: 12,
                  color: _AppColors.danger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _AppColors.onSurfaceMedium,
                      side: const BorderSide(color: _AppColors.divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Huỷ',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: _onConfirm,
                    child: const Text(
                      'Xác nhận',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Work Order Bottom Sheet ────────────────────────────────────────────────────
class _WorkOrderBottomSheet extends StatefulWidget {
  final WorkOrderEntity? selectedWorkOrder;
  final ValueChanged<WorkOrderEntity> onSelected;

  const _WorkOrderBottomSheet({
    this.selectedWorkOrder,
    required this.onSelected,
  });

  @override
  State<_WorkOrderBottomSheet> createState() => _WorkOrderBottomSheetState();
}

class _WorkOrderBottomSheetState extends State<_WorkOrderBottomSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_onSearchChanged);
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        context.read<WorkOrderProvider>().searchWorkOrders(_searchCtrl.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: _AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 14),
              decoration: BoxDecoration(
                color: _AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: _AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.list_alt_outlined,
                    color: _AppColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Chọn công đơn',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _AppColors.onSurface,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: _AppColors.onSurfaceMedium,
                  ),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // Search Box
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(fontSize: 14, color: _AppColors.onSurface),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: _AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                hintText: 'Tìm kiếm công đơn...',
                hintStyle: const TextStyle(
                  color: _AppColors.onSurfaceLight,
                  fontSize: 13.5,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: _AppColors.onSurfaceMedium,
                  size: 20,
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _searchCtrl,
                  builder: (ctx, val, child) => val.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            size: 18,
                            color: _AppColors.onSurfaceMedium,
                          ),
                          onPressed: () {
                            _searchCtrl.clear();
                            context.read<WorkOrderProvider>().loadWorkOrders();
                          },
                        )
                      : const SizedBox.shrink(),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: _AppColors.primary,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          const Divider(height: 1, color: _AppColors.divider),

          // List
          Expanded(
            child: Consumer<WorkOrderProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: _AppColors.primary,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Đang tải danh sách công đơn...',
                          style: TextStyle(
                            color: _AppColors.onSurfaceMedium,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _AppColors.danger.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.wifi_off_rounded,
                              color: _AppColors.danger,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            provider.errorMessage ?? 'Đã xảy ra lỗi',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _AppColors.onSurfaceMedium,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () => context
                                .read<WorkOrderProvider>()
                                .loadWorkOrders(),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (provider.workOrders.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _searchCtrl.text.isNotEmpty
                              ? Icons.search_off_rounded
                              : Icons.inbox_outlined,
                          color: _AppColors.onSurfaceLight,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _searchCtrl.text.isNotEmpty
                              ? 'Không tìm thấy kết quả'
                              : 'Không có công đơn nào',
                          style: const TextStyle(
                            color: _AppColors.onSurfaceMedium,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 5),
                  itemCount: provider.workOrders.length,
                  separatorBuilder: (ctx, idx) => const Divider(
                    height: 1,
                    color: _AppColors.divider,
                    indent: 16,
                    endIndent: 16,
                  ),
                  itemBuilder: (context, index) {
                    final wo = provider.workOrders[index];
                    final isSelected = widget.selectedWorkOrder?.id == wo.id;
                    return InkWell(
                      onTap: () {
                        widget.onSelected(wo);
                        Navigator.pop(context);
                      },
                      child: Container(
                        color: isSelected
                            ? _AppColors.primaryLight.withValues(alpha: 0.5)
                            : Colors.transparent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? _AppColors.primary
                                    : _AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                wo.priority.toString(),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : _AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    wo.title,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.w800
                                          : FontWeight.w700,
                                      fontSize: 14,
                                      color: isSelected
                                          ? _AppColors.primary
                                          : _AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    wo.materialDescription,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isSelected
                                          ? _AppColors.primary.withValues(
                                              alpha: 0.8,
                                            )
                                          : _AppColors.onSurfaceMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                color: _AppColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
