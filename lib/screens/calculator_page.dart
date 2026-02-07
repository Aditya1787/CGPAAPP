import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/subject.dart';
import '../widgets/animated_card.dart';
import '../widgets/subject_card.dart';

class CGPACalculatorPage extends StatefulWidget {
  const CGPACalculatorPage({super.key});

  @override
  State<CGPACalculatorPage> createState() => _CGPACalculatorPageState();
}

class _CGPACalculatorPageState extends State<CGPACalculatorPage> {
  int _selectedSemester = 1;
  int _totalSemesters = 8;
  List<List<Subject>> _allSemestersSubjects = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _totalSemesters = prefs.getInt('totalSemesters') ?? 8;

    _allSemestersSubjects = List.generate(_totalSemesters, (_) => []);

    for (int i = 1; i <= _totalSemesters; i++) {
      final subjectsData = prefs.getStringList('semester_$i') ?? [];
      final subjects = subjectsData.map((jsonString) {
        final map = jsonDecode(jsonString) as Map<String, dynamic>;
        return Subject.fromMap(map);
      }).toList();
      _allSemestersSubjects[i - 1] = subjects;

      if (subjects.isEmpty && i == 1) {
        _allSemestersSubjects[0] = List.generate(
          5,
          (index) => Subject(
            name: 'Subject ${index + 1}',
            score: 0,
            credit: 3.0,
            point: 0,
            grade: 'E',
          ),
        );
      }
    }

    setState(() => _loading = false);
  }

  Future<void> _saveSubjects(int semesterIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final subjectsJson = _allSemestersSubjects[semesterIndex]
        .map((subject) => jsonEncode(subject.toMap()))
        .toList();
    await prefs.setStringList('semester_${semesterIndex + 1}', subjectsJson);
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'O':
        return Colors.green;
      case 'A+':
        return Colors.lightGreen;
      case 'A':
        return Colors.blue.shade800;
      case 'B+':
        return Colors.lightBlue;
      case 'B':
        return Colors.blue.shade400;
      case 'C':
        return Colors.yellow.shade700;
      case 'E':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  (int, String) _calculatePointAndGrade(int score) {
    if (score < 40) return (0, 'E');
    if (score < 50) return (5, 'C');
    if (score < 60) return (6, 'B');
    if (score < 70) return (7, 'B+');
    if (score < 80) return (8, 'A');
    if (score < 90) return (9, 'A+');
    return (10, 'O');
  }

  double _calculateTGPA(List<Subject> subjects) {
    if (subjects.isEmpty) return 0.0;
    double totalPoints = 0.0;
    double totalCredits = 0.0;

    for (final subject in subjects) {
      totalPoints += subject.point * subject.credit;
      totalCredits += subject.credit;
    }

    return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
  }

  double _calculateCGPA() {
    double totalTGPA = 0.0;
    int semestersWithData = 0;

    for (int i = 0; i < _totalSemesters; i++) {
      final tgpa = _calculateTGPA(_allSemestersSubjects[i]);
      if (tgpa > 0) {
        totalTGPA += tgpa;
        semestersWithData++;
      }
    }

    return semestersWithData > 0 ? totalTGPA / semestersWithData : 0.0;
  }

  void _updateSubject(int index, Subject updatedSubject) {
    setState(() {
      _allSemestersSubjects[_selectedSemester - 1][index] = updatedSubject;
    });
    _saveSubjects(_selectedSemester - 1);
  }

  void _addSubject(Subject subject) {
    setState(() {
      _allSemestersSubjects[_selectedSemester - 1].add(subject);
    });
    _saveSubjects(_selectedSemester - 1);
  }

  void _showAddSubjectDialog() {
    String name = '';
    String score = '';
    String credit = '';
    int point = 0;
    String grade = 'E';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            void updateCalculation() {
              final scoreNum = int.tryParse(score) ?? 0;
              final (calcPoint, calcGrade) = _calculatePointAndGrade(scoreNum);
              point = calcPoint;
              grade = calcGrade;
            }

            return AlertDialog(
              title: const Text('Add New Subject'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Subject Name',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        name = value;
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Score (0-100)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        score = value;
                        updateCalculation();
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: const InputDecoration(
                        labelText: 'Credit',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        credit = value;
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _getGradeColor(grade).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _getGradeColor(grade)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Text(
                                'Point',
                                style: TextStyle(fontSize: 12),
                              ),
                              Text(
                                '$point',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              const Text(
                                'Grade',
                                style: TextStyle(fontSize: 12),
                              ),
                              Text(
                                grade,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: _getGradeColor(grade),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final scoreNum = int.tryParse(score) ?? 0;
                    final creditNum = double.tryParse(credit) ?? 0.0;
                    if (name.isNotEmpty && scoreNum >= 0 && creditNum > 0) {
                      final (finalPoint, finalGrade) = _calculatePointAndGrade(
                        scoreNum,
                      );
                      _addSubject(
                        Subject(
                          name: name,
                          score: scoreNum,
                          credit: creditNum,
                          point: finalPoint,
                          grade: finalGrade,
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Add Subject'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentSubjects = _allSemestersSubjects[_selectedSemester - 1];
    final tgpa = _calculateTGPA(currentSubjects);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CGPA Calculator'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple.shade50, Colors.purple.shade50],
              ),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_totalSemesters, (index) {
                      final semesterNum = index + 1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ChoiceChip(
                          label: Text('Sem $semesterNum'),
                          selected: _selectedSemester == semesterNum,
                          selectedColor: Colors.deepPurple,
                          labelStyle: TextStyle(
                            color: _selectedSemester == semesterNum
                                ? Colors.white
                                : Colors.deepPurple,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => _selectedSemester = semesterNum);
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.purple.shade600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Semester TGPA',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tgpa.toStringAsFixed(2),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 10, color: Colors.black26),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Overall CGPA: ${_calculateCGPA().toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    '📚 Subjects',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...currentSubjects.asMap().entries.map((entry) {
                    final index = entry.key;
                    final subject = entry.value;

                    return AnimatedCard(
                      delay: index * 50,
                      child: SubjectCard(
                        key: ValueKey('${_selectedSemester}_$index'),
                        subject: subject,
                        onUpdate: (updatedSubject) =>
                            _updateSubject(index, updatedSubject),
                        gradeColor: _getGradeColor(subject.grade),
                        onCalculateGrade: _calculatePointAndGrade,
                      ),
                    );
                  }),
                  const SizedBox(height: 20),
                  AnimatedCard(
                    delay: currentSubjects.length * 50,
                    child: ElevatedButton.icon(
                      onPressed: _showAddSubjectDialog,
                      icon: const Icon(Icons.add_circle_outline),
                      label: const Text('➕ Add New Subject'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
