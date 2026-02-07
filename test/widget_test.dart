import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const CGPAApp());
}

class CGPAApp extends StatelessWidget {
  const CGPAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CGPA Calculator',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const InitialScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  bool _loading = true;
  bool _hasUserData = false;

  @override
  void initState() {
    super.initState();
    _checkUserData();
  }

  Future<void> _checkUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final hasData = prefs.getString('userName') != null;
    setState(() {
      _hasUserData = hasData;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return _hasUserData ? const HomePage() : const SetupPage();
  }
}

class SetupPage extends StatefulWidget {
  const SetupPage({super.key});

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _collegeController = TextEditingController();
  final TextEditingController _degreeController = TextEditingController();
  final TextEditingController _semestersController = TextEditingController(text: '8');
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Profile'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Your Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _collegeController,
                  decoration: const InputDecoration(
                    labelText: 'College Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter college name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _degreeController,
                  decoration: const InputDecoration(
                    labelText: 'Degree Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.assignment),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter degree name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _semestersController,
                  decoration: const InputDecoration(
                    labelText: 'Total Semesters',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.format_list_numbered),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter total semesters';
                    }
                    final num = int.tryParse(value);
                    if (num == null || num < 1 || num > 20) {
                      return 'Enter a valid number (1-20)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red, size: 24),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '⚠️ Do not clear app cache or app data. All saved CGPA data will be permanently lost.',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: _saving ? null : _saveAndContinue,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Continue',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', _nameController.text.trim());
    await prefs.setString('collegeName', _collegeController.text.trim());
    await prefs.setString('degreeName', _degreeController.text.trim());
    await prefs.setInt('totalSemesters', int.parse(_semestersController.text.trim()));

    // Initialize empty data for all semesters
    for (int i = 1; i <= int.parse(_semestersController.text.trim()); i++) {
      await prefs.setStringList('semester_$i', []);
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('CGPA Companion'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                children: [
                  const Icon(Icons.celebration, size: 50, color: Colors.blue),
                  const SizedBox(height: 16),
                  FutureBuilder(
                    future: SharedPreferences.getInstance(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Text(
                          'Hey Champ! Ready to crush this semester? 😎',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18),
                        );
                      }
                      final prefs = snapshot.data as SharedPreferences;
                      final name = prefs.getString('userName') ?? 'Student';
                      return Text(
                        'Yo ${name.split(' ')[0]}! Let\'s calculate some GPA magic! ✨',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'One calculation at a time, future topper! 🚀',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 60),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CGPACalculatorPage()),
                );
              },
              icon: const Icon(Icons.calculate, size: 28),
              label: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'CGPA Calculator',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              icon: const Icon(Icons.person, size: 28),
              label: const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Profile',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                side: BorderSide(color: Theme.of(context).primaryColor),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Subject {
  String name;
  int score;
  double credit;
  int point;
  String grade;

  Subject({
    required this.name,
    required this.score,
    required this.credit,
    required this.point,
    required this.grade,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'score': score,
      'credit': credit,
      'point': point,
      'grade': grade,
    };
  }

  static Subject fromMap(Map<String, dynamic> map) {
    return Subject(
      name: map['name'] as String,
      score: map['score'] as int,
      credit: (map['credit'] as num).toDouble(),
      point: map['point'] as int,
      grade: map['grade'] as String,
    );
  }
}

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
      if (subjectsData.isNotEmpty) {
        final subjects = subjectsData.map((jsonStr) {
          try {
            final map = json.decode(jsonStr);
            return Subject.fromMap(map);
          } catch (e) {
            return Subject(
              name: 'Subject',
              score: 0,
              credit: 3.0,
              point: 0,
              grade: 'E',
            );
          }
        }).toList();
        _allSemestersSubjects[i-1] = subjects;
      } else {
        // Only create default subjects for first semester if empty
        if (i == 1) {
          _allSemestersSubjects[0] = List.generate(5, (index) => Subject(
            name: 'Subject ${index + 1}',
            score: 0,
            credit: 3.0,
            point: 0,
            grade: 'E',
          ));
        }
      }
    }
    
    setState(() => _loading = false);
  }

  Future<void> _saveSubjects(int semesterIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final subjectsJson = _allSemestersSubjects[semesterIndex]
        .map((subject) => json.encode(subject.toMap()))
        .toList();
    await prefs.setStringList('semester_${semesterIndex + 1}', subjectsJson);
  }

  Color _getGradeColor(String grade) {
    switch (grade) {
      case 'O': return Colors.lightGreen.shade600;
      case 'A+': return Colors.blue.shade900;
      case 'A': return Colors.blue.shade800;
      case 'B+': return Colors.lightBlue.shade600;
      case 'B': return Colors.lightBlue.shade500;
      case 'C': return Colors.yellow.shade700;
      case 'E': return Colors.red.shade600;
      default: return Colors.grey;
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
      final subjects = _allSemestersSubjects[i];
      if (subjects.isNotEmpty) {
        bool hasValidData = false;
        for (final subject in subjects) {
          if (subject.score > 0 || subject.name != 'Subject') {
            hasValidData = true;
            break;
          }
        }
        if (hasValidData) {
          totalTGPA += _calculateTGPA(subjects);
          semestersWithData++;
        }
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
    TextEditingController nameController = TextEditingController();
    TextEditingController scoreController = TextEditingController();
    TextEditingController creditController = TextEditingController(text: '3.0');
    int point = 0;
    String grade = 'E';

    void updateCalculation() {
      final scoreNum = int.tryParse(scoreController.text) ?? 0;
      final (calcPoint, calcGrade) = _calculatePointAndGrade(scoreNum);
      point = calcPoint;
      grade = calcGrade;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Add New Subject'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Subject Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: scoreController,
                      decoration: const InputDecoration(
                        labelText: 'Score (0-100)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        setStateDialog(() {
                          updateCalculation();
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: creditController,
                      decoration: const InputDecoration(
                        labelText: 'Credit',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                              const Text('Point', style: TextStyle(fontSize: 12)),
                              Text('$point', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            children: [
                              const Text('Grade', style: TextStyle(fontSize: 12)),
                              Text(grade, style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: _getGradeColor(grade),
                              )),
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
                    final name = nameController.text.trim();
                    final scoreNum = int.tryParse(scoreController.text) ?? 0;
                    final creditNum = double.tryParse(creditController.text) ?? 0.0;
                    if (name.isNotEmpty && scoreNum >= 0 && scoreNum <= 100 && creditNum > 0) {
                      final (finalPoint, finalGrade) = _calculatePointAndGrade(scoreNum);
                      _addSubject(Subject(
                        name: name,
                        score: scoreNum,
                        credit: creditNum,
                        point: finalPoint,
                        grade: finalGrade,
                      ));
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please enter valid values (Score: 0-100, Credit > 0)'),
                          backgroundColor: Colors.red,
                        ),
                      );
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

  Widget _buildSubjectCard(int index, Subject subject) {
    // Create unique controllers for each subject
    TextEditingController nameController = TextEditingController(text: subject.name);
    TextEditingController scoreController = TextEditingController(text: subject.score == 0 ? '' : subject.score.toString());
    TextEditingController creditController = TextEditingController(text: subject.credit.toStringAsFixed(1));

    return Card(
      key: ValueKey('subject_${_selectedSemester}_$index'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Name',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    onChanged: (value) {
                      _updateSubject(index, Subject(
                        name: value,
                        score: subject.score,
                        credit: subject.credit,
                        point: subject.point,
                        grade: subject.grade,
                      ));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: scoreController,
                    decoration: const InputDecoration(
                      labelText: 'Score (0-100)',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final score = int.tryParse(value) ?? 0;
                      final (point, grade) = _calculatePointAndGrade(score);
                      _updateSubject(index, Subject(
                        name: subject.name,
                        score: score,
                        credit: subject.credit,
                        point: point,
                        grade: grade,
                      ));
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: creditController,
                    decoration: const InputDecoration(
                      labelText: 'Credit',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      final credit = double.tryParse(value) ?? 0.0;
                      _updateSubject(index, Subject(
                        name: subject.name,
                        score: subject.score,
                        credit: credit,
                        point: subject.point,
                        grade: subject.grade,
                      ));
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text('Point', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Text(
                      subject.point.toString(),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text('Grade', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getGradeColor(subject.grade).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getGradeColor(subject.grade)),
                      ),
                      child: Text(
                        subject.grade,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: _getGradeColor(subject.grade),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final currentSubjects = _allSemestersSubjects[_selectedSemester - 1];
    final tgpa = _calculateTGPA(currentSubjects);
    final cgpa = _calculateCGPA();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CGPA Calculator'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: Colors.blue.shade50,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_totalSemesters, (index) {
                  final semesterNum = index + 1;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ChoiceChip(
                      label: Text('Sem $semesterNum'),
                      selected: _selectedSemester == semesterNum,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _selectedSemester = semesterNum);
                        }
                      },
                      selectedColor: Colors.blue.shade200,
                      labelStyle: TextStyle(
                        color: _selectedSemester == semesterNum ? Colors.white : Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            'Semester TGPA',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          Text(
                            tgpa.toStringAsFixed(2),
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: tgpa >= 8 ? Colors.green : 
                                    tgpa >= 6 ? Colors.blue : 
                                    tgpa >= 5 ? Colors.orange : Colors.red,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Overall CGPA: ${cgpa.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Subjects',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...currentSubjects.asMap().entries.map((entry) {
                    final index = entry.key;
                    final subject = entry.value;
                    return _buildSubjectCard(index, subject);
                  }),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _showAddSubjectDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('➕ Add Subject'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late String _userName = '';
  late String _collegeName = '';
  late String _degreeName = '';
  late int _totalSemesters = 8;
  List<double> _semesterTGPAs = [];
  double _cgpa = 0.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? '';
      _collegeName = prefs.getString('collegeName') ?? '';
      _degreeName = prefs.getString('degreeName') ?? '';
      _totalSemesters = prefs.getInt('totalSemesters') ?? 8;
      
      // Calculate TGPAs
      _semesterTGPAs = List.generate(_totalSemesters, (index) {
        final subjectsData = prefs.getStringList('semester_${index + 1}') ?? [];
        if (subjectsData.isEmpty) return 0.0;
        
        final subjects = subjectsData.map((jsonStr) {
          try {
            final map = json.decode(jsonStr);
            return Subject.fromMap(map);
          } catch (e) {
            return Subject(
              name: 'Subject',
              score: 0,
              credit: 3.0,
              point: 0,
              grade: 'E',
            );
          }
        }).toList();
        
        double totalPoints = 0.0;
        double totalCredits = 0.0;
        for (final subject in subjects) {
          totalPoints += subject.point * subject.credit;
          totalCredits += subject.credit;
        }
        
        return totalCredits > 0 ? totalPoints / totalCredits : 0.0;
      });
      
      // Calculate CGPA
      double totalTGPA = 0.0;
      int semestersWithData = 0;
      for (final tgpa in _semesterTGPAs) {
        if (tgpa > 0) {
          totalTGPA += tgpa;
          semestersWithData++;
        }
      }
      _cgpa = semestersWithData > 0 ? totalTGPA / semestersWithData : 0.0;
    });
  }

  Color _getGradeColor(double tgpa) {
    if (tgpa >= 8) return Colors.green;
    if (tgpa >= 6) return Colors.blue;
    if (tgpa >= 5) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.blue.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _degreeName,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      _collegeName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'Overall CGPA',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _getGradeColor(_cgpa).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getGradeColor(_cgpa)),
                      ),
                      child: Text(
                        _cgpa.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: _getGradeColor(_cgpa),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const Text(
                      'Semester-wise TGPA',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._semesterTGPAs.asMap().entries.map((entry) {
                      final index = entry.key;
                      final tgpa = entry.value;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Semester ${index + 1}',
                                  style: const TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: tgpa > 0 ? _getGradeColor(tgpa).withOpacity(0.1) : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: tgpa > 0 ? _getGradeColor(tgpa) : Colors.grey),
                              ),
                              child: Text(
                                tgpa > 0 ? tgpa.toStringAsFixed(2) : 'Not set',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: tgpa > 0 ? _getGradeColor(tgpa) : Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                border: Border.all(color: Colors.red.shade200),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning, color: Colors.red, size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '⚠️ Do not clear app cache or app data. All saved CGPA data will be permanently lost.',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
