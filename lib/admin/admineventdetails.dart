import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:intl/intl.dart';

class EventDetailsScreen extends StatelessWidget {
  final String eventId;

  EventDetailsScreen({required this.eventId}) {
    // Validate eventId to ensure it's not empty
    if (eventId.isEmpty) {
      throw ArgumentError("Event ID cannot be empty");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppbar(context, "Event Details"),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('events')
            .doc(eventId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Event not found'));
          } else {
            var eventData = snapshot.data!.data() as Map<String, dynamic>;
            var title = eventData['title'] ?? 'No Title';
            final date = (eventData['date'] as Timestamp).toDate();
            final formattedDate = DateFormat('yyyy-MM-dd').format(date);
            var description = eventData['description'] ?? 'No Description';
            var location = eventData['location'] ?? 'No Location';
            var participants =
                List<String>.from(eventData['participants'] ?? []);

            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Event image placeholder (use real image if available)

                    SizedBox(height: 16.0),
                    // Event title
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    // Event description
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.black54,
                      ),
                    ),
                    SizedBox(height: 16),
                    // Event details in card format
                    Card(
                      color: Color.fromARGB(255, 199, 236, 232),
                      elevation: 4,
                      margin: EdgeInsets.only(bottom: 16.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildDetailRow('Date', formattedDate),
                            _buildDetailRow('Location', location),
                          ],
                        ),
                      ),
                    ),
                    // Participants list
                    Text(
                      'Participants',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8.0),
                    ...participants.map((participant) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.person, color: Colors.teal),
                          title: Text(participant),
                        )),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
