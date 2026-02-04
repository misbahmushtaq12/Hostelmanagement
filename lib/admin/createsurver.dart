import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';
import 'package:hostelmanagementapp/common/roundbutton.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';

class CreateSurveyScreen extends StatefulWidget {
  @override
  _CreateSurveyScreenState createState() => _CreateSurveyScreenState();
}

class _CreateSurveyScreenState extends State<CreateSurveyScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final List<Map<String, dynamic>> questions = [];

  void _addQuestion() {
    setState(() {
      questions.add({
        'question_text': '',
        'question_type': 'text',
        'options': [],
      });
    });
  }

  void _addOption(int index) {
    setState(() {
      questions[index]['options'].add('');
    });
  }

  void createSurvey() async {
    if (titleController.text.isEmpty || questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please fill in the title and add at least one question.',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('surveys').add({
      'title': titleController.text,
      'description': descriptionController.text,
      'questions': questions,
      'created_by': SessionController().getUserID(),
      'created_at': Timestamp.now(),
      'is_active': true,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Survey created successfully!',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: EdgeInsets.all(10),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Create Survey"),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextField(titleController, 'Survey Title'),
            SizedBox(height: 16.h),
            _buildTextField(descriptionController, 'Survey Description'),
            SizedBox(height: 16.h),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                return _buildQuestionCard(index);
              },
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _addQuestion,
              child: Text('Add Question'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            RoundButton(
              buttonText: "Create Survey",
              onTap: createSurvey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return CustomTextField(
      controller: controller,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xffd1d8ff)),
      ),
      inputHint: label,
    );
  }

  Widget _buildQuestionCard(int index) {
    return Card(
      margin: EdgeInsets.only(bottom: 16.0),
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              onChanged: (value) {
                questions[index]['question_text'] = value;
              },
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xffd1d8ff)),
              ),
              inputHint: 'Question ${index + 1}',
            ),
            SizedBox(height: 12.0),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: questions[index]['question_type'],
                    onChanged: (String? newValue) {
                      setState(() {
                        questions[index]['question_type'] = newValue!;
                      });
                    },
                    items: <String>[
                      'Text',
                      'Multiple choice',
                      'Rating',
                    ].map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value.toLowerCase(),
                        child: Text(value),
                      );
                    }).toList(),
                    decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Colors.teal,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: const BorderSide(
                          color: Colors.teal,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      labelText: 'Type',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.teal,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.0),
                if (questions[index]['question_type'] == 'multiple choice')
                  ElevatedButton(
                    onPressed: () => _addOption(index),
                    child: Text('Add Option'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(horizontal: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12.0),
            if (questions[index]['question_type'] == 'multiple choice')
              ...questions[index]['options'].asMap().entries.map((entry) {
                int optIndex = entry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: CustomTextField(
                    onChanged: (value) {
                      questions[index]['options'][optIndex] = value;
                    },
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                    ),
                    inputHint: 'Option ${optIndex + 1}',
                  ),
                );
              }).toList(),
          ],
        ),
      ),
    );
  }
}
