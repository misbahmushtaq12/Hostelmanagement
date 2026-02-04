import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/admin/adminviewresponsescreen.dart';
import 'package:hostelmanagementapp/admin/createsurver.dart';
import 'package:hostelmanagementapp/common/appbar.dart';

class SurveyListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Surveys"),
      body: Container(
        color: Colors.grey[100],
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('surveys').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData)
              return Center(child: CircularProgressIndicator());

            var surveys = snapshot.data!.docs;

            if (surveys.isEmpty) {
              return Center(child: Text('No surveys available.'));
            }

            return ListView.builder(
              padding: EdgeInsets.all(8.0),
              itemCount: surveys.length,
              itemBuilder: (context, index) {
                var survey = surveys[index].data() as Map<String, dynamic>;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15.r),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.tealAccent,
                        child: Icon(Icons.poll, color: Colors.white),
                      ),
                      title: Text(
                        survey['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18.sp,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 4.h),
                          Text(
                            survey['description'],
                            style: TextStyle(
                                fontSize: 14.sp, color: Colors.grey[600]),
                          ),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(
                                survey['is_active']
                                    ? Icons.check_circle
                                    : Icons.cancel,
                                color: survey['is_active']
                                    ? Colors.green
                                    : Colors.red,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                survey['is_active'] ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  color: survey['is_active']
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: Switch(
                        value: survey['is_active'],
                        onChanged: (bool value) async {
                          try {
                            await FirebaseFirestore.instance
                                .collection('surveys')
                                .doc(surveys[index].id)
                                .update({'is_active': value});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Survey ${value ? 'activated' : 'deactivated'}.',
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold),
                                ),
                                backgroundColor:
                                    value ? Colors.teal : Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: EdgeInsets.all(10),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to update survey status.',
                                  style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold),
                                ),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                margin: EdgeInsets.all(10),
                              ),
                            );
                          }
                        },
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ViewSurveyResponsesScreen(
                              surveyId: surveys[index].id,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        tooltip: 'Create a new survey',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreateSurveyScreen()),
          );
        },
        backgroundColor: Colors.teal,
      ),
    );
  }
}
