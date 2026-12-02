import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import '../models/sessions.dart';
import 'attendance_repository.dart';

class RealtimeAttendanceRepository implements AttendanceRepository {
  DatabaseReference get _sessions =>
      FirebaseDatabase.instance.ref('sessions');

  String _key(String studentId) =>
      studentId.replaceAll(RegExp(r'[.#$\[\]/]'), '_');

  Session _toSession(String id, Map data) {
    return Session(
      id: id,
      title: (data['title'] ?? '') as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (data['createdAt'] ?? 0) as int,
      ),
      isOpen: (data['isOpen'] ?? true) as bool,
    );
  }

  Attendee _toAttendee(String key, Map data) {
    return Attendee(
      studentId: (data['studentId'] ?? key) as String,
      name: (data['name'] ?? '') as String,
      scannedAt: DateTime.fromMillisecondsSinceEpoch(
        (data['scannedAt'] ?? 0) as int,
      ),
    );
  }

  @override
  Stream<List<Session>> watchSessions() {
    return _sessions.onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <Session>[];
      final list = <Session>[];
      value.forEach((key, data) {
        if (data is Map) list.add(_toSession(key as String, data));
      });
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  @override
  Stream<List<Attendee>> watchAttendees(String sessionId) {
    return _sessions.child(sessionId).child('attendees').onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <Attendee>[];
      final list = <Attendee>[];
      value.forEach((key, data) {
        if (data is Map) list.add(_toAttendee(key as String, data));
      });
      list.sort((a, b) => a.scannedAt.compareTo(b.scannedAt));
      return list;
    });
  }

  @override
  Future<Session> createSession(String title) async {
    final ref = _sessions.push();
    final now = DateTime.now();
    await ref.set({
      'title': title,
      'createdAt': now.millisecondsSinceEpoch,
      'isOpen': true,
    });
    return Session(id: ref.key!, title: title, createdAt: now);
  }

  @override
  Future<void> renameSession(String sessionId, String title) async {
    await _sessions.child(sessionId).update({'title': title});
  }

  @override
  Future<void> closeSession(String sessionId) async {
    await _sessions.child(sessionId).update({'isOpen': false});
  }

  @override
  Future<void> reopenSession(String sessionId) async {
    await _sessions.child(sessionId).update({'isOpen': true});
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    await _sessions.child(sessionId).remove();
  }

  @override
  Future<void> markPresent(String sessionId, Attendee attendee) async {
    final sessionSnap = await _sessions.child(sessionId).get();
    if (!sessionSnap.exists || sessionSnap.value is! Map) {
      throw const AttendanceException('Unknown session. Is this the right QR?');
    }
    final data = sessionSnap.value as Map;
    if ((data['isOpen'] ?? true) == false) {
      throw const AttendanceException('This session is already closed.');
    }
    final ref = _sessions
        .child(sessionId)
        .child('attendees')
        .child(_key(attendee.studentId));
    final existing = await ref.get();
    if (existing.exists) {
      throw const AttendanceException('You are already marked present.');
    }
    await ref.set({
      'studentId': attendee.studentId,
      'name': attendee.name,
      'scannedAt': attendee.scannedAt.millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> removeAttendee(String sessionId, String studentId) async {
    await _sessions
        .child(sessionId)
        .child('attendees')
        .child(_key(studentId))
        .remove();
  }
}