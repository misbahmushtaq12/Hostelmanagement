import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hostelmanagementapp/common/appbar.dart';
import 'package:hostelmanagementapp/services/sessionmanager.dart';
import 'package:intl/intl.dart';

class StudentEventDetailsScreen extends StatelessWidget {
  final String eventId;

  StudentEventDetailsScreen({required this.eventId}) {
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
            final formattedDate = DateFormat('MMM dd, yyyy').format(date);

            var description = eventData['description'] ?? 'No Description';
            var location = eventData['location'] ?? 'No Location';

            // Convert participants to list of strings
            List<dynamic> participants = eventData['participants'] ?? [];

            // Convert maxparticipants to int if it is a string
            final maxParticipants = (eventData['maxparticipants'] is String)
                ? int.tryParse(eventData['maxparticipants']) ?? 100
                : (eventData['maxparticipants'] as int? ?? 100);

            final userId = SessionController().getUserID();

            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .snapshots(),
              builder: (context, userSnapshot) {
                if (userSnapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                } else if (userSnapshot.hasError) {
                  return Center(child: Text('Error: ${userSnapshot.error}'));
                } else if (!userSnapshot.hasData ||
                    !userSnapshot.data!.exists) {
                  return Center(child: Text('User not found'));
                } else {
                  var userData =
                      userSnapshot.data!.data() as Map<String, dynamic>;
                  var userFirstName = userData['firstname'] ?? 'Unknown User';
                  bool alreadyRSVPed = participants.contains(userFirstName);

                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 16),
                        _buildDetailRow(
                            Icons.date_range, 'Date', formattedDate),
                        SizedBox(height: 10),
                        _buildDetailRow(
                            Icons.location_pin, 'Location', location),
                        SizedBox(height: 10),
                        _buildDetailRow(Icons.people, 'Participants',
                            '${participants.length}/$maxParticipants'),
                        SizedBox(height: 16),
                        Text(
                          description,
                          style: TextStyle(fontSize: 16.sp),
                        ),
                        SizedBox(height: 24),
                        Center(
                          child: Column(
                            children: [
                              ElevatedButton(
                                onPressed: (alreadyRSVPed ||
                                        participants.length >= maxParticipants)
                                    ? null
                                    : () async {
                                        final confirmed =
                                            await _showConfirmationDialog(
                                                context);
                                        if (confirmed) {
                                          try {
                                            await _rsvpForEvent(
                                                eventId, userFirstName);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                  content: Text(
                                                      'You have joined the event!')),
                                            );
                                          } catch (e) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                  content: Text(
                                                      'Failed to join the event')),
                                            );
                                          }
                                        }
                                      },
                                style: ElevatedButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 40, vertical: 15),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  backgroundColor: Colors.teal,
                                ),
                                child: Text(
                                  alreadyRSVPed
                                      ? 'You are already attending'
                                      : participants.length >= maxParticipants
                                          ? 'Event is full'
                                          : 'Join Event',
                                  style: TextStyle(
                                      fontSize: 16.sp, color: Colors.white),
                                ),
                              ),
                              if (alreadyRSVPed)
                                TextButton(
                                  onPressed: () async {
                                    final confirmed =
                                        await _showConfirmationDialog(context,
                                            isCancel: true);
                                    if (confirmed) {
                                      try {
                                        await _removeRsvpForEvent(
                                            eventId, userFirstName);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'You have left the event')),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                              content: Text(
                                                  'Failed to leave the event')),
                                        );
                                      }
                                    }
                                  },
                                  child: Text(
                                    'Cancel RSVP',
                                    style: TextStyle(
                                        color: Colors.red, fontSize: 16.sp),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
            );
          }
        },
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.teal, size: 24.sp),
        SizedBox(width: 10),
        Text(
          '$label: ',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 16.sp),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Future<void> _rsvpForEvent(String eventId, String userFirstName) async {
    await FirebaseFirestore.instance.collection('events').doc(eventId).update({
      'participants': FieldValue.arrayUnion([userFirstName]),
    });
  }

  Future<void> _removeRsvpForEvent(String eventId, String userFirstName) async {
    await FirebaseFirestore.instance.collection('events').doc(eventId).update({
      'participants': FieldValue.arrayRemove([userFirstName]),
    });
  }

  Future<bool> _showConfirmationDialog(BuildContext context,
      {bool isCancel = false}) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isCancel ? 'Cancel RSVP' : 'Join Event'),
          content: Text(isCancel
              ? 'Are you sure you want to cancel your RSVP?'
              : 'Are you sure you want to join this event?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'No',
                style: TextStyle(color: Colors.red),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Yes', style: TextStyle(color: Colors.teal)),
            ),
          ],
        );
      },
    ).then((value) => value ?? false);
  }
}
