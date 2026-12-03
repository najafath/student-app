import 'dart:io';

class StudentNotFoundException implements Exception {
  String message;

  StudentNotFoundException(this.message);

  @override
  String toString() => message;
}

class InvalidGradeException implements Exception {
  String message;

  InvalidGradeException(this.message);

  @override
  String toString() => message;
}


abstract class Person {
  int id;
  String name;

  Person({
    required this.id,
    required this.name,
  });

  void displayDetails();
}


mixin Gradable {
  List<double> grades = [];

  void addGrade(double grade) {
    if (grade < 0 || grade > 100) {
      throw InvalidGradeException(
        "Grade must be between 0 and 100",
      );
    }

    grades.add(grade);
    print("Grade added successfully");
  }

  double calculateAverage() {
    if (grades.isEmpty) return 0;

    double total = grades.fold(
      0.0,
      (sum, grade) => sum + grade,
    );

    return total / grades.length;
  }
}

// MIXIN REPORTABLE

mixin Reportable {
  void generateReport(String title) {
    print("\n===== $title =====");
  }
}



class Student extends Person with Gradable, Reportable {
  Student({
    required int id,
    required String name,
    List<double> initialGrades = const [],
  }) : super(id: id, name: name) {
    for (double grade in initialGrades) {
      addGrade(grade);
    }
  }

  @override
  void displayDetails() {
    print("Student ID: $id");
    print("Student Name: $name");
    print("Grades: $grades");
    print("Average: ${calculateAverage()}");
  }
}



class Teacher extends Person with Reportable {
  String subject;

  Teacher({
    required int id,
    required String name,
    required this.subject,
  }) : super(id: id, name: name);

  @override
  void displayDetails() {
    print("Teacher ID: $id");
    print("Teacher Name: $name");
    print("Subject: $subject");
  }
}


class StudentManagement {
  List<Student> students = [];

  // ADD STUDENT

  void addStudent(Student student) {
    if (students.any((s) => s.id == student.id)) {
      throw Exception("Student ID already exists");
    }

    students.add(student);
    print("${student.name} added successfully");
  }

  // REMOVE STUDENT

  void removeStudent(int id) {
    int index = students.indexWhere(
      (student) => student.id == id,
    );

    if (index == -1) {
      throw StudentNotFoundException(
        "Student with ID $id not found",
      );
    }

    String name = students[index].name;
    students.removeAt(index);

    print("$name removed successfully");
  }

  // SEARCH STUDENT

  Student findStudent(int id) {
    for (Student student in students) {
      if (student.id == id) {
        return student;
      }
    }

    throw StudentNotFoundException(
      "Student with ID $id not found",
    );
  }

  // FILTER STUDENTS

  List<Student> filterStudents(double mark) {
    return students
        .where((student) =>
            student.calculateAverage() >= mark)
        .toList();
  }

  // ITERATE STUDENTS

  void displayAllStudents() {
    if (students.isEmpty) {
      print("No student records available");
      return;
    }

    for (Student student in students) {
      student.displayDetails();
      print("----------------------");
    }
  }

  // POINT 5 - TOTAL USING FOLD

  double calculateTotal() {
    return students.fold(
      0.0,
      (sum, student) =>
          sum + student.grades.fold(
            0.0,
            (a, b) => a + b,
          ),
    );
  }

  // OVERALL AVERAGE USING FOLD

  double calculateOverallAverage() {
    int count = students.fold(
      0,
      (sum, student) => sum + student.grades.length,
    );

    if (count == 0) return 0;

    return calculateTotal() / count;
  }

  // REPLACE STUDENT RECORDS

  void replaceStudents(List<Student> newStudents) {
    students = newStudents;
  }
}


class MockDatabase {
  static List<Map<String, dynamic>> database = [];

  // SAVE STUDENTS

  static Future<void> saveStudents(
    List<Student> students,
  ) async {
    print("Saving student data...");

    await Future.delayed(
      Duration(seconds: 2),
    );

    database = students.map((student) {
      return {
        'id': student.id,
        'name': student.name,
        'grades': List<double>.from(student.grades),
      };
    }).toList();

    print("Student data saved successfully");
  }

  // FETCH STUDENTS

  static Future<List<Student>> fetchStudents() async {
    print("Fetching student data...");

    await Future.delayed(
      Duration(seconds: 2),
    );

    return database.map((data) {
      return Student(
        id: data['id'],
        name: data['name'],
        initialGrades: List<double>.from(data['grades']),
      );
    }).toList();
  }
}

String readInput(String message) {
  stdout.write(message);
  return stdin.readLineSync()?.trim() ?? "";
}

int readInt(String message) {
  int? value = int.tryParse(readInput(message));

  if (value == null) {
    throw FormatException("Enter a valid number");
  }

  return value;
}

double readDouble(String message) {
  double? value = double.tryParse(readInput(message));

  if (value == null) {
    throw FormatException("Enter a valid number");
  }

  return value;
}


Future<void> main() async {
  StudentManagement management = StudentManagement();

  bool running = true;

  while (running) {
    print("\n================================");
    print("     STUDENT MANAGEMENT APP");
    print("================================");
    print("1. Add Student");
    print("2. View All Students");
    print("3. Remove Student");
    print("4. Search Student");
    print("5. Filter Students");
    print("6. Calculate Total & Average");
    print("7. Save Student Data");
    print("8. Fetch Student Data");
    print("9. Add Grade to Student");
    print("10. Display Teacher Details");
    print("0. Exit");
    print("================================");

    String choice = readInput("Enter your choice: ");

    try {
      switch (choice) {

        // ADD STUDENT

        case '1':
          int id = readInt("Enter Student ID: ");
          String name = readInput("Enter Student Name: ");

          int count = readInt("How many grades? ");

          if (count < 0) {
            throw FormatException(
              "Grade count cannot be negative",
            );
          }

          Student student = Student(
            id: id,
            name: name,
          );

          for (int i = 0; i < count; i++) {
            double grade = readDouble(
              "Enter Grade ${i + 1}: ",
            );

            student.addGrade(grade);
          }

          management.addStudent(student);
          break;

        // VIEW ALL STUDENTS

        case '2':
          management.displayAllStudents();
          break;

        // REMOVE STUDENT

        case '3':
          int id = readInt("Enter Student ID to remove: ");

          management.removeStudent(id);
          break;

        // SEARCH STUDENT

        case '4':
          int id = readInt("Enter Student ID to search: ");

          Student result = management.findStudent(id);

          result.generateReport("STUDENT DETAILS");
          result.displayDetails();
          break;

        // FILTER STUDENTS

        case '5':
          double mark = readDouble(
            "Enter minimum average: ",
          );

          List<Student> filtered =
              management.filterStudents(mark);

          if (filtered.isEmpty) {
            print("No matching students found");
          } else {
            print("\nFiltered Students:");

            for (Student student in filtered) {
              student.displayDetails();
              print("----------------------");
            }
          }
          break;

        // TOTAL AND AVERAGE

        case '6':
          print("Total Grades: ${management.calculateTotal()}");

          print(
            "Overall Average: "
            "${management.calculateOverallAverage()}",
          );
          break;

        // SAVE DATA

        case '7':
          await MockDatabase.saveStudents(
            management.students,
          );
          break;

        // FETCH DATA

        case '8':
          List<Student> fetched =
              await MockDatabase.fetchStudents();

          management.replaceStudents(fetched);

          print("Data fetched successfully");

          management.displayAllStudents();
          break;

        // ADD GRADE

        case '9':
          int id = readInt("Enter Student ID: ");

          Student student = management.findStudent(id);

          double grade = readDouble("Enter New Grade: ");

          student.addGrade(grade);

          print("New Average: ${student.calculateAverage()}");
          break;

        // TEACHER DETAILS

        case '10':
          int id = readInt("Enter Teacher ID: ");
          String name = readInput("Enter Teacher Name: ");
          String subject = readInput("Enter Subject: ");

          Teacher teacher = Teacher(
            id: id,
            name: name,
            subject: subject,
          );

          teacher.generateReport("TEACHER DETAILS");
          teacher.displayDetails();
          break;

        // EXIT

        case '0':
          running = false;
          print("Thank you for using Student Management App");
          break;

        default:
          print("Invalid choice. Try again.");
      }

    } on StudentNotFoundException catch (e) {
      print("Error: $e");

    } on InvalidGradeException catch (e) {
      print("Invalid Grade: $e");

    } on FormatException catch (e) {
      print("Input Error: ${e.message}");

    } catch (e) {
      print("Error: $e");
    }
  }
}