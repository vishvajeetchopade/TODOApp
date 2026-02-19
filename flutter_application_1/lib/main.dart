import 'package:flutter/material.dart';
import 'package:flutter_application_1/data/local/db_helper.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // ✅ FIXED HERE
  final DBHelper db = DBHelper.getInstance();

  List<Map<String, dynamic>> allNotes = [];

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchNotes();
  }

  void fetchNotes() async {
    allNotes = await db.getAllNotes();
    setState(() {});
  }

  void showBottomSheet({bool isUpdate = false, int? sno}) {
    if (!isUpdate) {
      titleController.clear();
      descController.clear();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,

      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 15,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isUpdate ? "Update Note" : "Add Note",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    descController.text.isEmpty) {
                  return;
                }

                bool result;

                if (isUpdate) {
                  result = await db.updateNote(
                    sno: sno!,
                    title: titleController.text,
                    desc: descController.text,
                  );
                } else {
                  result = await db.addNote(
                    title: titleController.text,
                    desc: descController.text,
                  );
                }

                if (result) fetchNotes();
                Navigator.pop(context);
              },
              child: Text(isUpdate ? "Update" : "Add"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notes App")),
      body: allNotes.isEmpty
          ? const Center(child: Text("No Notes Yet"))
          : ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text('${index + 1}'),
                  title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]),
                  subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC]),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          titleController.text =
                              allNotes[index][DBHelper.COLUMN_NOTE_TITLE];
                          descController.text =
                              allNotes[index][DBHelper.COLUMN_NOTE_DESC];

                          showBottomSheet(
                            isUpdate: true,
                            sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO],
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await db.deleteNote(
                            sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO],
                          );
                          fetchNotes();
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showBottomSheet(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
