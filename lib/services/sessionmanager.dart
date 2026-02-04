/*class SessionController {
  static final SessionController _session = SessionController._internal();
  String? userid;
  factory SessionController() {
    return _session;
  }
  SessionController._internal() {}
}
*/
class SessionController {
  static final SessionController _instance = SessionController._internal();
  String? userid;

  factory SessionController() {
    return _instance;
  }

  SessionController._internal();

  void setUserID(String id) {
    print("Setting user ID: $id");
    userid = id;
  }

  String? getUserID() {
    return userid;
  }

  void clearUserID() {
    print("Clearing user ID");
    userid = null;
  }
}
