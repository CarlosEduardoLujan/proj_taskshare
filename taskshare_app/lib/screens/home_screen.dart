import 'package:flutter/material.dart';

import 'tarefas_screen.dart';
import 'usuarios_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: TaskShareAppBar(),
        body: TabBarView(children: [TarefasScreen(), UsuariosScreen()]),
      ),
    );
  }
}

class TaskShareAppBar extends StatelessWidget implements PreferredSizeWidget {
  const TaskShareAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(112);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('TaskShare'),
      bottom: const TabBar(
        tabs: [
          Tab(icon: Icon(Icons.task_alt), text: 'Tarefas'),
          Tab(icon: Icon(Icons.people_alt), text: 'Usuarios'),
        ],
      ),
    );
  }
}
