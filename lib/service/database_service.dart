import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:todo_firebase/models/todo_model.dart';

const String todoRef = 'todos';

class DatabaseService {
  final firestore = FirebaseFirestore.instance;
  late final CollectionReference _todosRef;

  DatabaseService() {
    _todosRef = firestore
        .collection(todoRef)
        .withConverter<Todo>(
          fromFirestore: (snapshots, _) => Todo.fromJson(snapshots.data()!),
          toFirestore: (todo, _) => todo.toJson(),
        ); //withconverter return a collection ref with schema associated with it. conforms specific strucutre that is todo
  }

  Stream<QuerySnapshot> getTodos() {
    return _todosRef.snapshots();
  }

  void addTodo(Todo todo) async {
    await _todosRef.add(todo);
  }

  void updateTodo(String todoId, Todo todo) {
    _todosRef.doc(todoId).update(todo.toJson());
  }

  void deleteTodo(String todoId) {
    _todosRef.doc(todoId).delete();
  }
}
