import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:todo_firebase/models/todo_model.dart';
import 'package:todo_firebase/service/database_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseService _databaseService = DatabaseService();
  late TextEditingController todoController;
  @override
  void initState() {
    todoController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: _appBar(),
      body: _buildUI(),
      floatingActionButton: FloatingActionButton(
        onPressed: _displayInputDialog,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  PreferredSizeWidget _appBar() {
    return AppBar(
      backgroundColor: Theme.of(context).colorScheme.primary,
      title: Text('Todo', style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildUI() {
    return SafeArea(
      child: Column(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.8,
            width: MediaQuery.of(context).size.width,
            child: StreamBuilder(
              stream: _databaseService.getTodos(),
              builder: (context, snapshots) {
                List todos = snapshots.data?.docs ?? [];
                if (todos.isEmpty) {
                  return Center(child: Text("Add a Todo"));
                }
                print(todos);
                return ListView.builder(
                  itemCount: todos.length,
                  itemBuilder: (context, index) {
                    final todoId = todos[index].id;
                    print(todoId);
                    Todo todo = todos[index].data();
                    return Padding(
                      padding: EdgeInsets.all(10),
                      child: ListTile(
                        tileColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        title: Text(todo.task),
                        subtitle: Text(
                          DateFormat(
                            'dd-MM-yyyy h:mm a',
                          ).format(todo.updatedOn.toDate()),
                        ),
                        trailing: Checkbox(
                          value: todo.isDone,
                          onChanged: (val) {
                            Todo updated = todo.copyWith(
                              isDone: !todo.isDone,
                              updatedOn: Timestamp.now(),
                            );
                            _databaseService.updateTodo(todoId, updated);
                          },
                        ),
                        onLongPress: () {
                          _databaseService.deleteTodo(todoId);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _displayInputDialog() async {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add a todo'),
          content: TextField(
            controller: todoController,
            decoration: InputDecoration(hintText: 'Todo..'),
          ),
          actions: [
            MaterialButton(
              onPressed: () {
                Todo todo = Todo(
                  task: todoController.text,
                  isDone: false,
                  createdOn: Timestamp.now(),
                  updatedOn: Timestamp.now(),
                );
                _databaseService.addTodo(todo);
                Navigator.pop(context);
                todoController.clear();
              },
              color: Theme.of(context).colorScheme.primary,
              textColor: Colors.white,

              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
