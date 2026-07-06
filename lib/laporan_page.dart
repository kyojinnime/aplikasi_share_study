import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import '../model/study_model.dart';
import '../service/database_helper.dart';

class LaporanPage extends StatefulWidget {
  final String adminName; // Nama admin yang login

  const LaporanPage({Key? key, required this.adminName}) : super(key: key);

  @override
  _LaporanPageState createState() => _LaporanPageState();
}

class _LaporanPageState extends State<LaporanPage> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  List<StudyModel> studies = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('id_ID', null).then((_) {
      _loadStudies();
    });
  }

  // Memuat data study berdasarkan bulan dan tahun
  Future<void> _loadStudies() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.getStudiesByMonth(
        month: selectedMonth,
        year: selectedYear,
      );
      setState(() {
        studies = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
          backgroundColor: Color(0xFFFF6B35),
        ),
      );
    }
  }

  // Dropdown untuk memilih bulan
  Widget _buildDropdownBulan() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFF6B35).withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<int>(
        value: selectedMonth,
        items: List.generate(
          12,
          (index) => DropdownMenuItem(
            value: index + 1,
            child: Text(
              DateFormat.MMMM('id_ID').format(DateTime(0, index + 1)),
              style: GoogleFonts.inter(
                color: Color(0xFF2D3748),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        onChanged: (value) {
          setState(() {
            selectedMonth = value!;
            _loadStudies();
          });
        },
        decoration: InputDecoration(
          labelText: 'Bulan',
          labelStyle: GoogleFonts.inter(color: Color(0xFF718096), fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        dropdownColor: Colors.white,
        style: GoogleFonts.inter(color: Color(0xFF2D3748), fontSize: 14),
      ),
    );
  }

  // Dropdown untuk memilih tahun
  Widget _buildDropdownTahun() {
    final currentYear = DateTime.now().year;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Color(0xFFFF6B35).withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<int>(
        value: selectedYear,
        items: List.generate(
          5,
          (index) => DropdownMenuItem(
            value: currentYear - index,
            child: Text(
              (currentYear - index).toString(),
              style: GoogleFonts.inter(
                color: Color(0xFF2D3748),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        onChanged: (value) {
          setState(() {
            selectedYear = value!;
            _loadStudies();
          });
        },
        decoration: InputDecoration(
          labelText: 'Tahun',
          labelStyle: GoogleFonts.inter(color: Color(0xFF718096), fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        dropdownColor: Colors.white,
        style: GoogleFonts.inter(color: Color(0xFF2D3748), fontSize: 14),
      ),
    );
  }

  // Fungsi untuk mencetak laporan PDF
  void _printPdf() async {
    if (studies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Tidak ada data study untuk dicetak'),
          backgroundColor: Color(0xFFFF6B35),
        ),
      );
      return;
    }

    final pdf = pw.Document();

    // Mengurutkan studies berdasarkan tanggal
    final sortedStudies =
        studies..sort(
          (a, b) => DateTime.parse(
            a.createdAt ?? '',
          ).compareTo(DateTime.parse(b.createdAt ?? '')),
        );

    final fontData = await PdfGoogleFonts.notoSansRegular();
    final fontBold = await PdfGoogleFonts.notoSansBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build:
            (context) => pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header Laporan
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        pw.Text(
                          'LAPORAN STUDY BULANAN',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            font: fontBold, // Tambahkan ini
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          'SHARE STUDY APP',
                          style: pw.TextStyle(
                            fontSize: 16,
                            font: fontData, // Tambahkan ini
                          ),
                        ),
                        pw.Text(
                          'Periode: ${DateFormat('MMMM yyyy', 'id_ID').format(DateTime(selectedYear, selectedMonth))}',
                          style: pw.TextStyle(
                            fontSize: 12,
                            font: fontData, // Tambahkan ini
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          'Dicetak oleh: ${widget.adminName}',
                          style: pw.TextStyle(
                            fontSize: 10,
                            font: fontData, // Tambahkan ini
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Divider(thickness: 1),
                pw.SizedBox(height: 20),

                // Ringkasan
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'RINGKASAN STUDY',
                      style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 14,
                        font: fontBold, // Tambahkan ini
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(width: 1),
                      ),
                      padding: const pw.EdgeInsets.all(8),
                      child: pw.Column(
                        children: [
                          pw.Row(
                            mainAxisAlignment:
                                pw.MainAxisAlignment.spaceBetween,
                            children: [
                              pw.Text(
                                'TOTAL STUDY',
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.orange800,
                                  font: fontBold, // Tambahkan ini
                                ),
                              ),
                              pw.Text(
                                '${studies.length} Study',
                                style: pw.TextStyle(
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.orange800,
                                  font: fontBold, // Tambahkan ini
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 20),

                // Detail Study
                pw.Align(
                  alignment: pw.Alignment.center,
                  child: pw.Text(
                    'DETAIL STUDY',
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      font: fontBold, // Tambahkan ini
                    ),
                  ),
                ),
                pw.SizedBox(height: 10),

                // Tabel Study
                pw.Table.fromTextArray(
                  cellStyle: pw.TextStyle(fontSize: 9, font: fontData),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                    font: fontBold,
                  ),
                  headers: ['No', 'Tanggal', 'Judul', 'Ringkasan', 'Penulis'],
                  data:
                      sortedStudies.asMap().entries.map((entry) {
                        int index = entry.key;
                        StudyModel study = entry.value;
                        return [
                          (index + 1).toString(),
                          DateFormat(
                            'dd/MM/yy',
                          ).format(DateTime.parse(study.createdAt ?? '')),
                          study.title.length > 30
                              ? '${study.title.substring(0, 30)}...'
                              : study.title,
                          study.summary.length > 50
                              ? '${study.summary.substring(0, 50)}...'
                              : study.summary,
                          study.fullname ?? 'Unknown User',
                        ];
                      }).toList(),
                ),

                pw.SizedBox(height: 30),

                // Tanda tangan
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('Admin,', style: pw.TextStyle(font: fontData)),
                        pw.SizedBox(height: 50),
                        pw.Text(
                          '(${widget.adminName})',
                          style: pw.TextStyle(font: fontData),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
      ),
    );

    // Tampilkan PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          'Laporan Study',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Section
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF6B35),
                    Color(0xFFFF9500),
                    Color(0xFFFFD23F),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFF6B35).withOpacity(0.3),
                    blurRadius: 15,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.analytics_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Laporan Study Bulanan',
                              style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Kelola dan analisis data study dengan mudah',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Admin: ${widget.adminName}',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Filter Section
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFFF6B35).withOpacity(0.1),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.filter_list_rounded,
                        color: Color(0xFFFF6B35),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Filter Periode',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildDropdownBulan()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDropdownTahun()),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Loading atau Ringkasan
            if (isLoading)
              Container(
                padding: EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF6B35).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF6B35),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Memuat data...',
                        style: GoogleFonts.inter(
                          color: Color(0xFF718096),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF6B35).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.summarize_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Ringkasan Study',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFFFF6B35).withOpacity(0.1),
                            Color(0xFFFF9500).withOpacity(0.1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Color(0xFFFF6B35).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Study',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${studies.length} Study',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (studies.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Study Terbaru:',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3748),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...studies
                          .take(3)
                          .map(
                            (study) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Color(0xFFFF6B35),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      study.title,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: Color(0xFF718096),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                    ] else
                      Container(
                        padding: EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.inbox_rounded,
                                color: Color(0xFF718096),
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tidak ada study pada periode ini',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: Color(0xFF718096),
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Tombol Cetak PDF
            Container(
              height: 56,
              decoration: BoxDecoration(
                gradient:
                    studies.isEmpty
                        ? LinearGradient(
                          colors: [Colors.grey.shade300, Colors.grey.shade400],
                        )
                        : LinearGradient(
                          colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                borderRadius: BorderRadius.circular(16),
                boxShadow:
                    studies.isEmpty
                        ? []
                        : [
                          BoxShadow(
                            color: Color(0xFFFF6B35).withOpacity(0.3),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
              ),
              child: ElevatedButton.icon(
                onPressed: studies.isEmpty ? null : _printPdf,
                icon: Icon(Icons.print_rounded, color: Colors.white, size: 20),
                label: Text(
                  'CETAK LAPORAN PDF',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Daftar Study (Preview)
            if (studies.isNotEmpty) ...[
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xFFFF6B35).withOpacity(0.1),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.list_alt_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Daftar Study',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ...studies.map(
                      (study) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(0xFFF8F9FE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Color(0xFFFF6B35).withOpacity(0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFFF6B35).withOpacity(0.2),
                                    Color(0xFFFF9500).withOpacity(0.2),
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  study.title.substring(0, 1).toUpperCase(),
                                  style: GoogleFonts.poppins(
                                    color: Color(0xFFFF6B35),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    study.title,
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2D3748),
                                      fontSize: 14,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    study.summary,
                                    style: GoogleFonts.inter(
                                      color: Color(0xFF718096),
                                      fontSize: 12,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Color(0xFFFF6B35).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                DateFormat(
                                  'dd/MM',
                                ).format(DateTime.parse(study.createdAt ?? '')),
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFFF6B35),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
