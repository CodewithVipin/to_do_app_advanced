class Todo {
  int? id;
  String title;
  bool isDone;
  int position;
  String date;

  Todo({
    this.id,
    required this.title,
    required this.isDone,
    required this.position,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'isDone': isDone ? 1 : 0,
    'position': position,
    'date': date,
  };

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1,
      position: map['position'],
      date: map['date'],
    );
  }
}
