import 'package:flutter/material.dart';
import '../models/subject.dart';

class SubjectCard extends StatefulWidget {
  final Subject subject;
  final Function(Subject) onUpdate;
  final Color gradeColor;
  final Function(int) onCalculateGrade;

  const SubjectCard({
    super.key,
    required this.subject,
    required this.onUpdate,
    required this.gradeColor,
    required this.onCalculateGrade,
  });

  @override
  State<SubjectCard> createState() => _SubjectCardState();
}

class _SubjectCardState extends State<SubjectCard> {
  late TextEditingController _nameController;
  late TextEditingController _scoreController;
  late TextEditingController _creditController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.subject.name);
    _scoreController = TextEditingController(
      text: widget.subject.score.toString(),
    );
    _creditController = TextEditingController(
      text: widget.subject.credit.toString(),
    );
  }

  @override
  void didUpdateWidget(SubjectCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subject.name != widget.subject.name &&
        _nameController.text != widget.subject.name) {
      _nameController.text = widget.subject.name;
    }
    if (oldWidget.subject.score != widget.subject.score &&
        _scoreController.text != widget.subject.score.toString()) {
      _scoreController.text = widget.subject.score.toString();
    }
    if (oldWidget.subject.credit != widget.subject.credit &&
        _creditController.text != widget.subject.credit.toString()) {
      _creditController.text = widget.subject.credit.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _scoreController.dispose();
    _creditController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Subject Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      prefixIcon: Icon(
                        Icons.book,
                        color: Colors.deepPurple.shade400,
                      ),
                    ),
                    onChanged: (value) {
                      widget.onUpdate(
                        Subject(
                          name: value,
                          score: widget.subject.score,
                          credit: widget.subject.credit,
                          point: widget.subject.point,
                          grade: widget.subject.grade,
                        ),
                      );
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
                    controller: _scoreController,
                    decoration: InputDecoration(
                      labelText: 'Score',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      prefixIcon: Icon(
                        Icons.score,
                        color: Colors.deepPurple.shade400,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final score = int.tryParse(value) ?? 0;
                      final (point, grade) = widget.onCalculateGrade(score);
                      widget.onUpdate(
                        Subject(
                          name: widget.subject.name,
                          score: score,
                          credit: widget.subject.credit,
                          point: point,
                          grade: grade,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _creditController,
                    decoration: InputDecoration(
                      labelText: 'Credit',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      prefixIcon: Icon(
                        Icons.credit_score,
                        color: Colors.deepPurple.shade400,
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final credit = double.tryParse(value) ?? 0.0;
                      widget.onUpdate(
                        Subject(
                          name: widget.subject.name,
                          score: widget.subject.score,
                          credit: credit,
                          point: widget.subject.point,
                          grade: widget.subject.grade,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: widget.gradeColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: widget.gradeColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        'Point',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subject.point.toString(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ],
                  ),
                  Container(width: 1, height: 40, color: Colors.grey.shade300),
                  Column(
                    children: [
                      const Text(
                        'Grade',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subject.grade,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: widget.gradeColor,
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
    );
  }
}
