import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/toast_helper.dart';
import '../utils/snackbar_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _dobController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _dobController.dispose();
    super.dispose();
  }

  // ================= ADD =================
  void addStudent() {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Age'),
              ),
              TextField(
                controller: _dobController,
                decoration: const InputDecoration(labelText: 'DOB'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      ToastHelper.showError('Add cancelled');
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () async {
                      if (_nameController.text.isEmpty ||
                          _ageController.text.isEmpty ||
                          _dobController.text.isEmpty) {
                        ToastHelper.showError('Please fill all fields');
                        return;
                      }

                      try {
                        await FirebaseFirestore.instance.collection('ist').add({
                          'name': _nameController.text,
                          'age': _ageController.text,
                          'dob': _dobController.text,
                        });

                        _nameController.clear();
                        _ageController.clear();
                        _dobController.clear();

                        ToastHelper.showSuccess('Student added successfully');
                        Navigator.pop(context);
                      } catch (e) {
                        ToastHelper.showError('Failed to add: $e');
                      }
                    },
                    child: const Text('Save'),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // ================= UPDATE =================
  void updateStudent(String docId, String name, String age, String dob) async {
    try {
      await FirebaseFirestore.instance.collection('ist').doc(docId).update({
        'name': name,
        'age': age,
        'dob': dob,
      });

      SnackBarHelper.show(context, 'Updated successfully', color: Colors.green);
    } catch (e) {
      SnackBarHelper.show(context, 'Failed to update: $e', color: Colors.red);
    }
  }

  // ================= DELETE =================
  void deleteStudent(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('ist').doc(docId).delete();
      ToastHelper.showError('Student deleted');
    } catch (e) {
      ToastHelper.showError('Failed to delete: $e');
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Directory'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('ist').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No students found'));
          }

          final users = snapshot.data!.docs
              .map((doc) =>
                  User.fromJson(doc.id, doc.data() as Map<String, dynamic>))
              .toList();

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(user.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Age: ${user.age}'),
                      Text('DOB: ${user.dob}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // EDIT
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.green),
                        onPressed: () {
                          final nameCtrl =
                              TextEditingController(text: user.name);
                          final ageCtrl =
                              TextEditingController(text: user.age);
                          final dobCtrl =
                              TextEditingController(text: user.dob);

                          showModalBottomSheet(
                            isScrollControlled: true,
                            context: context,
                            builder: (context) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  left: 20,
                                  right: 20,
                                  top: 20,
                                  bottom:
                                      MediaQuery.of(context).viewInsets.bottom +
                                          20,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: nameCtrl,
                                      decoration: const InputDecoration(
                                          labelText: 'Name'),
                                    ),
                                    TextField(
                                      controller: ageCtrl,
                                      keyboardType: TextInputType.number,
                                      decoration: const InputDecoration(
                                          labelText: 'Age'),
                                    ),
                                    TextField(
                                      controller: dobCtrl,
                                      decoration: const InputDecoration(
                                          labelText: 'DOB'),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () {
                                            ToastHelper.showError(
                                                'Edit cancelled');
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () {
                                            if (nameCtrl.text.isEmpty ||
                                                ageCtrl.text.isEmpty ||
                                                dobCtrl.text.isEmpty) {
                                              ToastHelper.showError(
                                                  'Please fill all fields');
                                              return;
                                            }

                                            updateStudent(
                                              user.docId,
                                              nameCtrl.text,
                                              ageCtrl.text,
                                              dobCtrl.text,
                                            );

                                            nameCtrl.dispose();
                                            ageCtrl.dispose();
                                            dobCtrl.dispose();
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Update'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),

                      // DELETE
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteStudent(user.docId),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addStudent,
        child: const Icon(Icons.add),
      ),
    );
  }
}
