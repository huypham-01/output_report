import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/models/quality_alert_dto.dart';
import '../../../data/models/quality_alert_submit_dto.dart';
import '../providers/quality_alert_provider.dart';

// ── Design Tokens ────────────────────────────────────────────────────────────
class _C {
  static const gradientStart = Color(0xFF1565C0);
  static const gradientMid = Color(0xFF1976D2);
  static const gradientEnd = Color(0xFF42A5F5);
  static const background = Color(0xFFF4F6FB);
  static const surface = Colors.white;
  static const onSurface = Color(0xFF1A1A2E);
  static const onSurfaceMedium = Color(0xFF5F6368);
  static const onSurfaceLight = Color(0xFF9AA0A6);
  static const divider = Color(0xFFE8EAED);

  static const alertRed = Color(0xFFD32F2F);
  static const alertRedLight = Color(0xFFFFEBEE);
  static const alertOrange = Color(0xFFE65100);
  static const alertGreen = Color(0xFF2E7D32);

  static const cardShadow1 = Color(0x121565C0);
  static const cardShadow2 = Color(0x08000000);
}

class _ReworkDefectEntry {
  final TextEditingController defectNameCtrl;
  final TextEditingController quantityCtrl;

  _ReworkDefectEntry({String defect = '', int qty = 0})
    : defectNameCtrl = TextEditingController(text: defect),
      quantityCtrl = TextEditingController(text: qty > 0 ? qty.toString() : '');

  void dispose() {
    defectNameCtrl.dispose();
    quantityCtrl.dispose();
  }
}

class QualityAlertSubmitScreen extends StatefulWidget {
  final QualityAlertItem alertItem;

  const QualityAlertSubmitScreen({super.key, required this.alertItem});

  @override
  State<QualityAlertSubmitScreen> createState() =>
      _QualityAlertSubmitScreenState();
}

class _QualityAlertSubmitScreenState extends State<QualityAlertSubmitScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _causeAnalysisCtrl;
  late final TextEditingController _preventionMethodCtrl;
  late final TextEditingController _completedAtCtrl;

  final List<_ReworkDefectEntry> _reworkDefectEntries = [];

  bool _isInfoExpanded = true;
  DateTime _selectedCompletedAt = DateTime.now();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _causeAnalysisCtrl = TextEditingController();
    _preventionMethodCtrl = TextEditingController();
    _completedAtCtrl = TextEditingController(
      text: _formatDateTime(_selectedCompletedAt),
    );

    // Initial 1 row for rework defect if empty
    _reworkDefectEntries.add(_ReworkDefectEntry());

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));

    _fadeController.forward();
  }

  @override
  void dispose() {
    _causeAnalysisCtrl.dispose();
    _preventionMethodCtrl.dispose();
    _completedAtCtrl.dispose();
    for (final entry in _reworkDefectEntries) {
      entry.dispose();
    }
    _fadeController.dispose();
    super.dispose();
  }

  String _formatDateTime(DateTime dt) {
    final year = dt.year.toString();
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    final second = dt.second.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute:$second';
  }

  Future<void> _pickCompletedDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedCompletedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedCompletedAt),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _selectedCompletedAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _completedAtCtrl.text = _formatDateTime(_selectedCompletedAt);
    });
  }

  void _addReworkDefectRow() {
    setState(() {
      _reworkDefectEntries.add(_ReworkDefectEntry());
    });
  }

  void _removeReworkDefectRow(int index) {
    if (_reworkDefectEntries.length <= 1) {
      // Clear fields if only 1 item
      setState(() {
        _reworkDefectEntries[0].defectNameCtrl.clear();
        _reworkDefectEntries[0].quantityCtrl.clear();
      });
      return;
    }
    setState(() {
      final removed = _reworkDefectEntries.removeAt(index);
      removed.dispose();
    });
  }

  int get _totalReworkDefectQuantity {
    int total = 0;
    for (final entry in _reworkDefectEntries) {
      total += int.tryParse(entry.quantityCtrl.text.trim()) ?? 0;
    }
    return total;
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete all required fields.'),
          backgroundColor: _C.alertRed,
        ),
      );
      return;
    }

    // Collect rework defects
    final List<ReworkDefectInput> reworkDefects = [];
    for (final entry in _reworkDefectEntries) {
      final name = entry.defectNameCtrl.text.trim();
      final qty = int.tryParse(entry.quantityCtrl.text.trim()) ?? 0;
      if (name.isNotEmpty || qty > 0) {
        reworkDefects.add(ReworkDefectInput(defectName: name, quantity: qty));
      }
    }

    final request = QualityAlertSubmitRequest(
      alertId: widget.alertItem.id,
      code: widget.alertItem.code,
      causeAnalysis: _causeAnalysisCtrl.text.trim(),
      preventionMethod: _preventionMethodCtrl.text.trim(),
      completedAt: _completedAtCtrl.text.trim(),
      reworkDefects: reworkDefects,
    );

    final provider = context.read<QualityAlertProvider>();
    final success = await provider.submitQualityAlert(request);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'Successfully submitted response for alert [${widget.alertItem.code}]!',
              ),
            ],
          ),
          backgroundColor: _C.alertGreen,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.submitError ??
                'Failed to submit the response. Please try again.',
          ),
          backgroundColor: _C.alertRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QualityAlertProvider>();

    return Scaffold(
      backgroundColor: _C.background,
      body: Stack(
        children: [
          // ── Gradient Header Background ─────────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 190,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_C.gradientStart, _C.gradientMid, _C.gradientEnd],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(36),
                  bottomRight: Radius.circular(36),
                ),
              ),
            ),
          ),

          // ── Main Content ───────────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    _buildAppBar(context),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildLoadedInfoCard(),
                              const SizedBox(height: 14),
                              _buildCauseAndPreventionCard(),
                              const SizedBox(height: 14),
                              _buildReworkDefectsCard(),
                              const SizedBox(height: 24),
                              _buildSubmitButton(provider),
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
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.4),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Respond to Quality Alert',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.alertItem.code,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Card 1: Loaded Information From Record ─────────────────────────────────
  Widget _buildLoadedInfoCard() {
    final item = widget.alertItem;

    return Container(
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
          BoxShadow(color: _C.cardShadow2, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header of card (tap to expand/collapse)
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _isInfoExpanded = !_isInfoExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: _C.gradientStart.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline_rounded,
                      color: _C.gradientStart,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Reported Alert Details',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: _C.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    _isInfoExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: _C.onSurfaceMedium,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),

          if (_isInfoExpanded) ...[
            const Divider(height: 1, color: _C.divider),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Problem box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _C.alertRedLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _C.alertRed.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          color: _C.alertRed,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Issue detected:',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: _C.alertRed,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.displayProblem,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: _C.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Info grid
                  _buildInfoRow('Alert ID', item.code),
                  _buildInfoRow('Product', item.displayProduct),
                  _buildInfoRow('Equipment (Machine)', item.displayEquipment),
                  _buildInfoRow('Department', item.department ?? 'Unknown'),
                  _buildInfoRow('Disposition', item.dispositionLabel),
                  _buildInfoRow('Reporter', item.reporter ?? 'Unknown'),
                  if (item.detectedAt != null && item.detectedAt!.isNotEmpty)
                    _buildInfoRow('Detected at', item.detectedAt!),

                  // Defect tags if available
                  if (item.defectStats.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Initially reported defects:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _C.onSurfaceMedium,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: item.defectStats.map((d) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _C.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: _C.divider),
                          ),
                          child: Text(
                            '${d.displayName} (${d.pieces ?? 1} pcs)',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: _C.onSurface,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12.5, color: _C.onSurfaceMedium),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: _C.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Card 2: Cause Analysis, Prevention & Completion Time ───────────────────
  Widget _buildCauseAndPreventionCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
          BoxShadow(color: _C.cardShadow2, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.edit_note_rounded, color: _C.gradientStart, size: 22),
              SizedBox(width: 8),
              Text(
                'Analysis & Corrective Actions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _C.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Root cause analysis
          _buildFieldLabel('Cause of the quality issue', isRequired: true),
          const SizedBox(height: 6),
          TextFormField(
            controller: _causeAnalysisCtrl,
            maxLines: 3,
            style: const TextStyle(fontSize: 13.5, color: _C.onSurface),
            decoration: _inputDecoration(
              hintText: 'Describe the root cause of the quality issue...',
              prefixIcon: Icons.psychology_outlined,
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter a cause analysis';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // 2. Prevention and corrective actions
          _buildFieldLabel(
            'Prevention and corrective actions',
            isRequired: true,
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _preventionMethodCtrl,
            maxLines: 3,
            style: const TextStyle(fontSize: 13.5, color: _C.onSurface),
            decoration: _inputDecoration(
              hintText:
                  'Enter corrective actions and measures to prevent recurrence...',
              prefixIcon: Icons.lightbulb_outline_rounded,
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter prevention and corrective actions';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // 3. Completion time
          _buildFieldLabel('Completion time', isRequired: true),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: _pickCompletedDateTime,
            child: AbsorbPointer(
              child: TextFormField(
                controller: _completedAtCtrl,
                style: const TextStyle(fontSize: 13.5, color: _C.onSurface),
                decoration: _inputDecoration(
                  hintText: 'Select completion date and time...',
                  prefixIcon: Icons.event_available_rounded,
                  suffixIcon: const Icon(
                    Icons.calendar_today_rounded,
                    color: _C.gradientStart,
                    size: 20,
                  ),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please select a completion time';
                  }
                  return null;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Card 3: Rework Defects & Quantities (Dynamic multiple entries) ──────────
  Widget _buildReworkDefectsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
          BoxShadow(color: _C.cardShadow2, blurRadius: 3, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.build_circle_outlined,
                color: _C.alertOrange,
                size: 22,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Defects remaining after rework',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _C.onSurface,
                  ),
                ),
              ),
              // Total quantity badge
              if (_totalReworkDefectQuantity > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _C.alertRedLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Total defective: $_totalReworkDefectQuantity pcs',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _C.alertRed,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter defect names and quantities found after rework',
            style: TextStyle(fontSize: 12, color: _C.onSurfaceMedium),
          ),
          const SizedBox(height: 14),

          // Dynamic Rows List
          ..._reworkDefectEntries.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _C.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _C.divider),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _C.gradientStart.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Item #${index + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _C.gradientStart,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Delete button
                      GestureDetector(
                        onTap: () => _removeReworkDefectRow(index),
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: _C.alertRed,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Defects remaining after rework
                  TextFormField(
                    controller: item.defectNameCtrl,
                    style: const TextStyle(fontSize: 13, color: _C.onSurface),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Defect name / description after rework...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: _C.onSurfaceLight,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.gradientStart),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Quantity of defects remaining after rework
                  TextFormField(
                    controller: item.quantityCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 13, color: _C.onSurface),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Quantity of defective items after rework...',
                      hintStyle: const TextStyle(
                        fontSize: 12,
                        color: _C.onSurfaceLight,
                      ),
                      suffixText: 'pcs',
                      suffixStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _C.onSurfaceMedium,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: _C.gradientStart),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),

          // Add Row Button
          OutlinedButton.icon(
            onPressed: _addReworkDefectRow,
            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
            label: const Text('Add post-rework defect'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _C.gradientStart,
              side: const BorderSide(color: _C.gradientStart),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ],
      ),
    );
  }

  // ── Submit Button ──────────────────────────────────────────────────────────
  Widget _buildSubmitButton(QualityAlertProvider provider) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_C.gradientStart, _C.gradientMid],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: _C.cardShadow1,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: provider.isSubmitting ? null : _onSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: provider.isSubmitting
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.send_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Submit Response',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: _C.onSurface,
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(
              color: _C.alertRed,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
      ],
    );
  }

  InputDecoration _inputDecoration({
    required String hintText,
    IconData? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: _C.background,
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 12.5, color: _C.onSurfaceLight),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: _C.onSurfaceMedium, size: 20)
          : null,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.gradientStart, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.alertRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _C.alertRed, width: 1.5),
      ),
    );
  }
}
