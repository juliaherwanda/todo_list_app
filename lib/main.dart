import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Todo List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
        fontFamily: "Sans",
      ),
      home: const TodoPage(),
    );
  }
}

// ===========================================================================
// MODEL TODO
// ===========================================================================
class Todo {
  String title;
  bool isDone;

  Todo({required this.title, this.isDone = false});

  Map<String, dynamic> toJson() => {
    'title': title,
    'isDone': isDone,
  };

  static Todo fromJson(Map<String, dynamic> json) =>
      Todo(title: json['title'], isDone: json['isDone']);
}

// ===========================================================================
// HALAMAN TODO
// ===========================================================================
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  List<Todo> todos = [];
  String filter = "all";

  @override
  void initState() {
    super.initState();
    loadTodos();
  }

  // ─────────────────────── LOAD DATA ───────────────────────
  Future<void> loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('todos');

    if (data != null) {
      final List decoded = jsonDecode(data);
      todos = decoded.map((e) => Todo.fromJson(e)).toList();
      setState(() {});
    }
  }

  // ─────────────────────── SAVE DATA ───────────────────────
  Future<void> saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(todos.map((e) => e.toJson()).toList());
    prefs.setString('todos', encoded);
  }

  // ─────────────────────── TAMBAH TODO ───────────────────────
  void addTodo() {
    TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.pink.shade50,
        title: const Text(
          "Tambah Todo",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.pink,
          ),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: "Judul",
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.pink),
            ),
            prefixIcon: Icon(Icons.star, color: Colors.pink.shade300),
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
            ),
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                todos.add(Todo(title: controller.text));
                saveTodos();
                setState(() {});
              }
              Navigator.pop(context);
            },
          )
        ],
      ),
    );
  }

  // ─────────────────────── EDIT TODO ───────────────────────
  void editTodo(int index) {
    TextEditingController controller =
    TextEditingController(text: todos[index].title);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.pink.shade50,
        title: const Text(
          "Edit Todo",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.pink),
        ),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: "Judul Baru",
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.pink),
            ),
            prefixIcon: Icon(Icons.edit, color: Colors.pink.shade300),
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
            child: const Text("Update", style: TextStyle(color: Colors.white)),
            onPressed: () {
              todos[index].title = controller.text;
              saveTodos();
              setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // FILTER DATA
    List<Todo> filtered = todos.where((todo) {
      if (filter == "done") return todo.isDone;
      if (filter == "undone") return !todo.isDone;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.pink.shade50,

      // ─────────────────────── APPBAR ───────────────────────
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text("Todo List", style: TextStyle(color: Colors.white)),
        actions: [
          PopupMenuButton(
            icon: const Icon(Icons.filter_alt, color: Colors.white),
            onSelected: (value) {
              filter = value;
              setState(() {});
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: "all", child: Text("Semua")),
              const PopupMenuItem(value: "done", child: Text("Selesai")),
              const PopupMenuItem(value: "undone", child: Text("Belum Selesai")),
            ],
          ),
        ],
      ),

      // ─────────────────────── BODY ───────────────────────
      body: filtered.isEmpty
          ? Center(
        child: Text(
          "Belum ada todo",
          style: TextStyle(fontSize: 18, color: Colors.pink.shade300),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final todo = filtered[index];
          final realIndex = todos.indexOf(todo);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            child: Card(
              elevation: 4,
              shadowColor: Colors.pink.shade300,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: ListTile(
                leading: Checkbox(
                  value: todo.isDone,
                  activeColor: Colors.pink,
                  onChanged: (value) {
                    todos[realIndex].isDone = value!;
                    saveTodos();
                    setState(() {});
                  },
                ),
                title: Text(
                  todo.title,
                  style: TextStyle(
                    fontSize: 16,
                    color: todo.isDone ? Colors.grey : Colors.black,
                    decoration: todo.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.pink),
                      onPressed: () => editTodo(realIndex),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        todos.removeAt(realIndex);
                        saveTodos();
                        setState(() {});
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),

      // ─────────────────────── FAB ───────────────────────
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: addTodo,
      ),
    );
  }
}
