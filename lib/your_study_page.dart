import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../service/database_helper.dart';
import '../model/study_model.dart';
import 'edit_page.dart';
import 'add_study_page.dart';

class YourStudyPage extends StatefulWidget {
  final String userId;

  const YourStudyPage({Key? key, required this.userId}) : super(key: key);

  @override
  _YourStudyPageState createState() => _YourStudyPageState();
}

class _YourStudyPageState extends State<YourStudyPage>
    with SingleTickerProviderStateMixin {
  List<StudyModel> studies = [];
  List<StudyModel> filteredStudies = [];
  bool isLoading = true;
  String selectedFilter = 'All';
  String searchQuery = '';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String userId = "";

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    loadStudies();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadStudies() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await DatabaseHelper.getStudiesByUser(widget.userId);
      setState(() {
        studies = result;
        filteredStudies = result;
        isLoading = false;
      });
      _animationController.forward();
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showSnackBar('Error loading studies: $e', isError: true);
    }
  }

  void _filterStudies() {
    setState(() {
      filteredStudies =
          studies.where((study) {
            final matchesSearch =
                searchQuery.isEmpty ||
                study.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
                study.summary.toLowerCase().contains(searchQuery.toLowerCase());

            final matchesFilter =
                selectedFilter == 'All' ||
                _getFilterCondition(study, selectedFilter);

            return matchesSearch && matchesFilter;
          }).toList();
    });
  }

  bool _getFilterCondition(StudyModel study, String filter) {
    final now = DateTime.now();
    final studyDate = DateTime.tryParse(study.createdAt ?? '') ?? now;

    switch (filter) {
      case 'Today':
        return studyDate.day == now.day &&
            studyDate.month == now.month &&
            studyDate.year == now.year;
      case 'This Week':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        return studyDate.isAfter(weekStart.subtract(Duration(days: 1)));
      case 'This Month':
        return studyDate.month == now.month && studyDate.year == now.year;
      default:
        return true;
    }
  }

  Future<void> deleteStudy(int studyId, int index) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text(
                'Konfirmasi Hapus',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menghapus study ini? Tindakan ini tidak dapat dibatalkan.',
            style: GoogleFonts.inter(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Batal',
                style: GoogleFonts.inter(
                  color: Color(0xFF718096),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Hapus',
                style: GoogleFonts.inter(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        bool success = await DatabaseHelper.deleteStudy(studyId);
        if (success) {
          setState(() {
            studies.removeAt(studies.indexWhere((s) => s.studyId == studyId));
            _filterStudies();
          });
          _showSnackBar('Study berhasil dihapus');
        } else {
          _showSnackBar('Gagal menghapus study', isError: true);
        }
      } catch (e) {
        _showSnackBar('Error: $e', isError: true);
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.inter(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red : Color(0xFF11998E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void showStudyDetail(StudyModel study) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          study.title,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close_rounded, color: Colors.white),
                      ),
                    ],
                  ),
                ),

                // Content
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (study.image != null && study.image!.isNotEmpty)
                          Container(
                            height: 200,
                            width: double.infinity,
                            margin: EdgeInsets.only(bottom: 20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                'http://localhost/share_study/uploads/${study.image}',
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    color: Colors.grey[300],
                                    child: Icon(
                                      Icons.image_not_supported_rounded,
                                      size: 64,
                                      color: Colors.grey[600],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                        _buildDetailSection('Ringkasan', study.summary),
                        SizedBox(height: 16),
                        _buildDetailSection(
                          'Poin Penting',
                          study.importantPoints,
                        ),
                        SizedBox(height: 16),
                        _buildDetailSection('Deskripsi', study.description),
                        SizedBox(height: 16),
                        _buildDetailSection('Catatan', study.notes),
                      ],
                    ),
                  ),
                ),

                // Action Buttons
                Container(
                  padding: EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => EditStudyPage(study: study),
                              ),
                            ).then((result) {
                              if (result == true) {
                                loadStudies();
                              }
                            });
                          },
                          icon: Icon(Icons.edit_rounded),
                          label: Text('Edit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF667EEA),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (study.studyId != null) {
                              int index = studies.indexWhere(
                                (s) => s.studyId == study.studyId,
                              );
                              if (index != -1) {
                                deleteStudy(study.studyId!, index);
                              }
                            }
                          },
                          icon: Icon(Icons.delete_rounded),
                          label: Text('Hapus'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Color(0xFF2D3748),
          ),
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Color(0xFFF8F9FE),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Color(0xFFE2E8F0)),
          ),
          child: Text(
            content,
            style: GoogleFonts.inter(height: 1.5, color: Color(0xFF4A5568)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          'Study Saya',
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
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                // Search Bar
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                        _filterStudies();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari study Anda...',
                      hintStyle: GoogleFonts.inter(color: Colors.grey),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color(0xFFFF6B35),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    style: GoogleFonts.inter(),
                  ),
                ),

                SizedBox(height: 16),

                // Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        ['All', 'Today', 'This Week', 'This Month']
                            .map(
                              (filter) => Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: FilterChip(
                                  label: Text(
                                    filter == 'All'
                                        ? 'Semua'
                                        : filter == 'Today'
                                        ? 'Hari Ini'
                                        : filter == 'This Week'
                                        ? 'Minggu Ini'
                                        : 'Bulan Ini',
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.w500,
                                      color:
                                          selectedFilter == filter
                                              ? Colors.white
                                              : Color(0xFF4A5568),
                                    ),
                                  ),
                                  selected: selectedFilter == filter,
                                  onSelected: (selected) {
                                    setState(() {
                                      selectedFilter = filter;
                                      _filterStudies();
                                    });
                                  },
                                  selectedColor: Color(0xFFFF6B35),
                                  backgroundColor: Colors.white,
                                  checkmarkColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                    side: BorderSide(
                                      color:
                                          selectedFilter == filter
                                              ? Color(0xFFFF6B35)
                                              : Color(0xFFE2E8F0),
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
              ],
            ),
          ),

          // Studies List
          Expanded(
            child:
                isLoading
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFFFF6B35),
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Memuat study Anda...',
                            style: GoogleFonts.inter(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                    : filteredStudies.isEmpty
                    ? _buildEmptyState()
                    : FadeTransition(
                      opacity: _fadeAnimation,
                      child: RefreshIndicator(
                        onRefresh: loadStudies,
                        color: Color(0xFFFF6B35),
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filteredStudies.length,
                          itemBuilder: (context, index) {
                            final study = filteredStudies[index];
                            return _buildStudyCard(study, index);
                          },
                        ),
                      ),
                    ),
          ),
        ],
      ),
       floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddStudyPage(userId: userId),
            ),
          );
        },
        backgroundColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        label: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Color(0xFFFF6B35).withOpacity(0.4),
                blurRadius: 15,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.add_rounded, color: Colors.white, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Buat Study',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              Icons.library_books_rounded,
              size: 64,
              color: Color(0xFFFF6B35),
            ),
          ),
          SizedBox(height: 24),
          Text(
            searchQuery.isNotEmpty
                ? 'Tidak ditemukan study yang sesuai'
                : 'Belum ada study yang dibuat',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3748),
            ),
          ),
          SizedBox(height: 8),
          Text(
            searchQuery.isNotEmpty
                ? 'Coba ubah kata kunci pencarian Anda'
                : 'Mulai buat study pertama Anda dan bagikan pengetahuan!',
            textAlign: TextAlign.center, // <-- pindahkan ke sini
            style: GoogleFonts.inter(fontSize: 16, color: Color(0xFF718096)),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyCard(StudyModel study, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => showStudyDetail(study),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Study Image/Icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child:
                    study.image != null && study.image!.isNotEmpty
                        ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            'http://localhost/share_study/uploads/${study.image}',
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.book_rounded,
                                color: Colors.white,
                                size: 28,
                              );
                            },
                          ),
                        )
                        : Icon(
                          Icons.book_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
              ),

              SizedBox(width: 16),

              // Study Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      study.title,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF2D3748),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      study.summary,
                      style: GoogleFonts.inter(
                        color: Color(0xFF718096),
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8),
                    if (study.createdAt != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFFF8F9FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          study.createdAt!,
                          style: GoogleFonts.inter(
                            color: Color(0xFF4A5568),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Action Button
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'detail') {
                    showStudyDetail(study);
                  } else if (value == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditStudyPage(study: study),
                      ),
                    ).then((result) {
                      if (result == true) {
                        loadStudies();
                      }
                    });
                  } else if (value == 'delete' && study.studyId != null) {
                    int originalIndex = studies.indexWhere(
                      (s) => s.studyId == study.studyId,
                    );
                    if (originalIndex != -1) {
                      deleteStudy(study.studyId!, originalIndex);
                    }
                  }
                },
                itemBuilder:
                    (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'detail',
                        child: Row(
                          children: [
                            Icon(
                              Icons.visibility_rounded,
                              size: 20,
                              color: Color(0xFF667EEA),
                            ),
                            SizedBox(width: 12),
                            Text('Lihat Detail', style: GoogleFonts.inter()),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_rounded,
                              size: 20,
                              color: Color(0xFF11998E),
                            ),
                            SizedBox(width: 12),
                            Text('Edit', style: GoogleFonts.inter()),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_rounded,
                              size: 20,
                              color: Colors.red,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Hapus',
                              style: GoogleFonts.inter(color: Colors.red),
                            ),
                          ],
                        ),
                      ),
                    ],
                icon: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Color(0xFFF8F9FE),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.more_vert_rounded,
                    color: Color(0xFF4A5568),
                    size: 20,
                  ),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
