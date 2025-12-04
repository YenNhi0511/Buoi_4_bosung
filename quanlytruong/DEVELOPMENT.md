# Development Notes for Quanlytruong

This project is staged into three phases: UI (done), Backend integration (Firestore skeleton added), and Advanced features (FCM, avatars, charts).

## Firestore collection schema (suggested)

- users (doc uid): {name, email, role}
- students (doc): {name, class, studentId}
- schedules: {title, time, classId, weekday}
- grades: {studentId, subject, grade, createdAt}
- notifications: {title, body, targetUserId, createdAt}

## Sample documents to add for quick testing

1. Users (create user via Firebase Console or app):

```
users/<uid> = {"name": "Phuong Nguyen", "email": "phuong@example.com", "role": "teacher"}
users/<uid2> = {"name": "Bao", "email": "bao@example.com", "role": "parent"}
users/<uid3> = {"name": "An", "email": "an@example.com", "role": "student"}
```

2. Students:

```
students/stu1 = {"name": "An", "class": "10A", "studentId": "stu1", "parentId": "<uid2>"}
```

3. Schedules:

```
schedules/s1 = {"title": "Toán", "time": "08:00 - 09:30", "classId": "10A", "weekday": "Mon"}
```

4. Grades:

```
grades/g1 = {"studentId": "stu1", "subject": "Toán", "grade": 9.5, "createdAt": "2025-11-25T00:00:00Z"}
```

## Local mock data

If you don't want to connect to Firebase yet, set `authProvider` to a mock user in `lib/providers/auth_provider.dart` by setting:

```dart
// For mock, comment FirebaseAuth usage and set a sample user:
_userModel = AppUser(id: 'mock', name: 'Long Nguyen', email: 'long@example.com', role: 'student');
```

## How to add a student

If you want to manually add a student document for testing, go to Firestore and add to the `students` collection a doc with fields `name`, `class`, `studentId`.

## Next steps you can implement

- Role-specific UI: parents see only child data; teachers have edit ability; admin has management pages
- Builder pages for Teacher to add grades and roll-call
- Integrate FCM: send push to subscribed topics or specific users
- Add chart with `fl_chart` for visualizing grade trends

If you want me to implement any of these steps, tell me which one you'd like next. I can implement UI, Firestore connections, and more, and provide detailed steps for you to test.
