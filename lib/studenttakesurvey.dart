import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';

class TakeSurveyScreen extends StatefulWidget {
  final String surveyId;

  TakeSurveyScreen({required this.surveyId});

  @override
  _TakeSurveyScreenState createState() => _TakeSurveyScreenState();
}

class _TakeSurveyScreenState extends State<TakeSurveyScreen> {
  Map<String, dynamic> _responses = {}; // Stores user responses
  String? _existingResponseId;
  Map<String, TextEditingController> _controllers = {}; // For text-based inputs
  bool _isLoading = false; // Controls loading during data submission/fetching

  @override
  void initState() {
    super.initState();
    _checkForExistingResponse(); // Check if user has already responded
  }

  @override
  void dispose() {
    // Dispose all controllers
    _controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _checkForExistingResponse() async {
    setState(() {
      _isLoading = true; // Only show loading indicator when fetching data
    });

    String userId = FirebaseAuth.instance.currentUser!.uid;

    QuerySnapshot responseSnapshot = await FirebaseFirestore.instance
        .collection('responses')
        .where('survey_id', isEqualTo: widget.surveyId)
        .where('user_id', isEqualTo: userId)
        .get();

    if (responseSnapshot.docs.isNotEmpty) {
      setState(() {
        _existingResponseId = responseSnapshot.docs.first.id;
        _responses =
            Map<String, dynamic>.from(responseSnapshot.docs.first['responses']);
      });
    }

    setState(() {
      _isLoading = false; // Stop loading after data is fetched
    });
  }

  Future<void> _submitResponses() async {
    // Validate all responses
    for (var questionKey in _controllers.keys) {
      if (_responses[questionKey] == null ||
          _responses[questionKey].toString().isEmpty) {
        _showSnackBar('Please answer all the questions', Colors.red);
        return;
      }
    }

    String userId = FirebaseAuth.instance.currentUser!.uid;

    try {
      setState(() {
        _isLoading = true; // Show loading only during submission
      });

      if (_existingResponseId != null) {
        // Update existing response
        await FirebaseFirestore.instance
            .collection('responses')
            .doc(_existingResponseId)
            .update({
          'responses': _responses.entries
              .map((entry) =>
                  {'question_id': entry.key, 'response_text': entry.value})
              .toList(),
          'updated_at': Timestamp.now(),
        });

        _showSnackBar('Responses updated successfully', Colors.teal);
      } else {
        // Add new response
        await FirebaseFirestore.instance.collection('responses').add({
          'survey_id': widget.surveyId,
          'user_id': userId,
          'responses': _responses.entries
              .map((entry) =>
                  {'question_id': entry.key, 'response_text': entry.value})
              .toList(),
          'submitted_at': Timestamp.now(),
        });

        _showSnackBar('Responses submitted successfully', Colors.teal);
      }

      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Failed to submit responses: $e', Colors.red);
    } finally {
      setState(() {
        _isLoading = false; // Stop loading after submission
      });
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Fill Feedback"),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('surveys')
            .doc(widget.surveyId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Survey not found'));
          }

          var survey = snapshot.data!.data() as Map<String, dynamic>;
          var questions = survey['questions'] as List<dynamic>?;

          if (questions == null || questions.isEmpty) {
            return Center(child: Text('No questions available'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: questions.length,
              itemBuilder: (context, index) {
                var question = questions[index] as Map<String, dynamic>;
                return _buildQuestionCard(question, index);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _submitResponses,
        child: Icon(
          Icons.check,
          color: Colors.white,
        ),
        backgroundColor: Colors.teal,
        tooltip: 'Submit Responses',
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question, int index) {
    String questionKey = 'question_$index';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Card(
        elevation: 2.0,
        child: ListTile(
          title: Text(
            question['question_text'] ?? 'No question text',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: _buildQuestionInput(question, index, questionKey),
        ),
      ),
    );
  }

  Widget _buildQuestionInput(
      Map<String, dynamic> question, int index, String questionKey) {
    if (!_controllers.containsKey(questionKey)) {
      _controllers[questionKey] = TextEditingController(
        text: _responses[questionKey] ?? '',
      );
    }

    List<String>? options = (question['options'] as List<dynamic>?)
        ?.map<String>((option) => option.toString())
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (question['question_type'] == 'text')
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextField(
                controller: _controllers[questionKey],
                onChanged: (value) {
                  _responses[questionKey] =
                      value; // Local update without setState
                },
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                ),
                inputHint: 'Your answer',
              ),
            ),
          if (question['question_type'] == 'multiple choice')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Options:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _responses[questionKey],
                    onChanged: (String? newValue) {
                      _responses[questionKey] = newValue; // Update locally
                    },
                    decoration: InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 19),
                      hintText: 'Select an option',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.teal),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: options?.map<DropdownMenuItem<String>>((option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          );
                        }).toList() ??
                        [],
                  ),
                ],
              ),
            ),
          if (question['question_type'] == 'rating')
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rating:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: (_responses[questionKey] != null
                        ? _responses[questionKey] as double
                        : 0.0),
                    onChanged: (newValue) {
                      setState(() {
                        _responses[questionKey] =
                            newValue; // Update with setState
                      });
                      _responses[questionKey] = newValue; // Update locally
                    },
                    min: 0,
                    max: 5,
                    divisions: 5,
                    label: '${_responses[questionKey]}',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}


/*import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/common/customtextfield.dart';

class TakeSurveyScreen extends StatefulWidget {
  final String surveyId;

  TakeSurveyScreen({required this.surveyId});

  @override
  _TakeSurveyScreenState createState() => _TakeSurveyScreenState();
}

class _TakeSurveyScreenState extends State<TakeSurveyScreen> {
  Map<String, dynamic> _responses = {};
  String? _existingResponseId;
  Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _checkForExistingResponse();
  }

  @override
  void dispose() {
    _controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _checkForExistingResponse() async {
    String userId = FirebaseAuth.instance.currentUser!.uid;

    QuerySnapshot responseSnapshot = await FirebaseFirestore.instance
        .collection('responses')
        .where('survey_id', isEqualTo: widget.surveyId)
        .where('user_id', isEqualTo: userId)
        .get();

    if (responseSnapshot.docs.isNotEmpty) {
      setState(() {
        _existingResponseId = responseSnapshot.docs.first.id;
        _responses =
            Map<String, dynamic>.from(responseSnapshot.docs.first['responses']);
      });
    }
  }

  Future<void> _submitResponses() async {
    // Check if any response is empty or missing
    for (var controller in _controllers.values) {
      if (controller.text.isEmpty) {
        _showSnackBar('Please answer all the questions', Colors.red);
        return;
      }
    }

    String userId = FirebaseAuth.instance.currentUser!.uid;

    try {
      if (_existingResponseId != null) {
        // Update existing response
        await FirebaseFirestore.instance
            .collection('responses')
            .doc(_existingResponseId)
            .update({
          'responses': _responses.entries
              .map((entry) =>
                  {'question_id': entry.key, 'response_text': entry.value})
              .toList(),
          'updated_at': Timestamp.now(),
        });

        _showSnackBar('Responses updated successfully', Colors.teal);
      } else {
        // Add new response
        await FirebaseFirestore.instance.collection('responses').add({
          'survey_id': widget.surveyId,
          'user_id': userId,
          'responses': _responses.entries
              .map((entry) =>
                  {'question_id': entry.key, 'response_text': entry.value})
              .toList(),
          'submitted_at': Timestamp.now(),
        });

        _showSnackBar('Responses submitted successfully', Colors.teal);
      }
      Navigator.pop(context);
    } catch (e) {
      _showSnackBar('Failed to submit responses: $e', Colors.red);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Fill Feedback"),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('surveys')
            .doc(widget.surveyId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Survey not found'));
          }

          var survey = snapshot.data!.data() as Map<String, dynamic>;
          var questions = survey['questions'] as List<dynamic>?;

          if (questions == null || questions.isEmpty) {
            return Center(child: Text('No questions available'));
          }

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView.builder(
              itemCount: questions.length,
              itemBuilder: (context, index) {
                var question = questions[index] as Map<String, dynamic>;
                return _buildQuestionCard(question, index);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _submitResponses,
        child: Icon(
          Icons.check,
          color: Colors.white,
        ),
        backgroundColor: Colors.teal,
        tooltip: 'Submit Responses',
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> question, int index) {
    String questionKey = 'question_$index';
    // List<String>? options = (question['options'] as List<dynamic>?)
    //    ?.map<String>((option) => option.toString())
    //  .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Card(
        elevation: 2.0,
        child: ListTile(
          title: Text(
            question['question_text'] ?? 'No question text',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: _buildQuestionInput(question, index, questionKey),
        ),
      ),
    );
  }

  Widget _buildQuestionInput(
      Map<String, dynamic> question, int index, String questionKey) {
    if (!_controllers.containsKey(questionKey)) {
      _controllers[questionKey] = TextEditingController(
        text: _responses[questionKey] ?? '',
      );
    }

    List<String>? options = (question['options'] as List<dynamic>?)
        ?.map<String>((option) => option.toString())
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (question['question_type'] == 'text')
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CustomTextField(
                controller: _controllers[questionKey],
                onChanged: (value) {
                  _responses[questionKey] = value;
                },
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xffd1d8ff)),
                ),
                inputHint: 'Your answer',
              ),
            ),
          if (question['question_type'] == 'multiple choice')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Options:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _responses[questionKey],
                    onChanged: (String? newValue) {
                      setState(() {
                        _responses[questionKey] = newValue;
                      });
                    },
                    decoration: InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 10, horizontal: 19),
                      hintText: 'Select an option',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.teal),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    items: options?.map<DropdownMenuItem<String>>((option) {
                          return DropdownMenuItem<String>(
                            value: option,
                            child: Text(option),
                          );
                        }).toList() ??
                        [],
                  ),
                  SizedBox(height: 8),
                  // Display options for debugging
                  Text(
                    'Available Options: ${options?.join(', ') ?? 'No options available'}',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            ),
          if (question['question_type'] == 'rating')
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Rating (1-5)',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    min: 1,
                    max: 5,
                    divisions: 4,
                    value: (_responses[questionKey] ?? 1).toDouble(),
                    onChanged: (double newValue) {
                      setState(() {
                        _responses[questionKey] = newValue;
                      });
                    },
                  ),
                  Text(
                    '${(_responses[questionKey] ?? 1).toStringAsFixed(0)}',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
*/