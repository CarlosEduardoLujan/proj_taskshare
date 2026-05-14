import 'package:flutter/material.dart';

import '../models/tarefa.dart';
import '../models/usuario.dart';
import '../services/tarefa_service.dart';
import '../services/usuario_service.dart';

class TarefasScreen extends StatefulWidget {
  const TarefasScreen({super.key});

  @override
  State<TarefasScreen> createState() => _TarefasScreenState();
}

class _TarefasScreenState extends State<TarefasScreen> {
  final _tarefaService = TarefaService();
  final _usuarioService = UsuarioService();
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();

  late Future<List<Tarefa>> _tarefasFuture;
  late Future<List<Usuario>> _usuariosFuture;

  bool _salvandoTarefa = false;
  int? _donoSelecionadoId;
  String _statusInicial = 'PENDENTE';
  final Set<int> _statusEmAtualizacao = {};
  final Set<int> _tarefasCompartilhando = {};
  final Map<int, int?> _amigoSelecionadoPorTarefa = {};

  @override
  void initState() {
    super.initState();
    _tarefasFuture = _tarefaService.listarTarefas();
    _usuariosFuture = _usuarioService.listar();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _recarregarTudo() async {
    final tarefasFuture = _tarefaService.listarTarefas();
    final usuariosFuture = _usuarioService.listar();
    setState(() {
      _tarefasFuture = tarefasFuture;
      _usuariosFuture = usuariosFuture;
    });
    await Future.wait([tarefasFuture, usuariosFuture]);
  }

  Future<void> _recarregarTarefas() {
    final future = _tarefaService.listarTarefas();
    setState(() => _tarefasFuture = future);
    return future;
  }

  Future<void> _criarTarefa() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final donoId = _donoSelecionadoId;
    if (donoId == null) {
      _mostrarMensagem('Selecione o dono da tarefa.');
      return;
    }

    setState(() => _salvandoTarefa = true);

    try {
      await _tarefaService.criar(
        titulo: _tituloController.text.trim(),
        descricao: _descricaoController.text.trim(),
        donoId: donoId,
        status: _statusInicial,
      );

      _tituloController.clear();
      _descricaoController.clear();
      setState(() => _statusInicial = 'PENDENTE');
      await _recarregarTarefas();
      _mostrarMensagem('Tarefa cadastrada com sucesso.');
    } catch (error) {
      _mostrarMensagem(error.toString());
    } finally {
      if (mounted) {
        setState(() => _salvandoTarefa = false);
      }
    }
  }

  Future<void> _atualizarStatus(Tarefa tarefa, String status) async {
    final tarefaId = tarefa.id;
    if (tarefaId == null || status == tarefa.status) {
      return;
    }

    setState(() => _statusEmAtualizacao.add(tarefaId));

    try {
      await _tarefaService.atualizarStatus(tarefaId: tarefaId, status: status);
      await _recarregarTarefas();
      _mostrarMensagem('Status atualizado.');
    } catch (error) {
      _mostrarMensagem(error.toString());
    } finally {
      if (mounted) {
        setState(() => _statusEmAtualizacao.remove(tarefaId));
      }
    }
  }

  Future<void> _compartilhar(Tarefa tarefa) async {
    final tarefaId = tarefa.id;
    if (tarefaId == null) {
      return;
    }

    final amigoId = _amigoSelecionadoPorTarefa[tarefaId];
    if (amigoId == null) {
      _mostrarMensagem('Selecione um amigo para compartilhar.');
      return;
    }

    setState(() => _tarefasCompartilhando.add(tarefaId));

    try {
      await _tarefaService.compartilhar(tarefaId: tarefaId, amigoId: amigoId);
      _amigoSelecionadoPorTarefa.remove(tarefaId);
      await _recarregarTarefas();
      _mostrarMensagem('Tarefa compartilhada.');
    } catch (error) {
      _mostrarMensagem(error.toString());
    } finally {
      if (mounted) {
        setState(() => _tarefasCompartilhando.remove(tarefaId));
      }
    }
  }

  void _mostrarMensagem(String texto) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _recarregarTudo,
      child: FutureBuilder<List<Usuario>>(
        future: _usuariosFuture,
        builder: (context, usuariosSnapshot) {
          final usuarios = usuariosSnapshot.data ?? const <Usuario>[];
          final carregandoUsuarios =
              usuariosSnapshot.connectionState == ConnectionState.waiting;

          return ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _buildFormulario(usuarios, carregandoUsuarios),
              const SizedBox(height: 16),
              FutureBuilder<List<Tarefa>>(
                future: _tarefasFuture,
                builder: (context, tarefasSnapshot) {
                  if (tarefasSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (tarefasSnapshot.hasError) {
                    return const _EstadoVazio(
                      icon: Icons.cloud_off,
                      text: 'Nao foi possivel carregar as tarefas.',
                    );
                  }

                  final tarefas = tarefasSnapshot.data ?? const <Tarefa>[];
                  if (tarefas.isEmpty) {
                    return const _EstadoVazio(
                      icon: Icons.task_outlined,
                      text: 'Nenhuma tarefa cadastrada.',
                    );
                  }

                  return Column(
                    children: tarefas
                        .map((tarefa) => _buildTarefaCard(tarefa, usuarios))
                        .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFormulario(List<Usuario> usuarios, bool carregandoUsuarios) {
    final donoValue =
        usuarios.any((usuario) => usuario.id == _donoSelecionadoId)
        ? _donoSelecionadoId
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Cadastrar tarefa',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              if (!carregandoUsuarios && usuarios.isEmpty) ...[
                const _InlineNotice(
                  icon: Icons.info_outline,
                  text: 'Cadastre um usuario antes de criar tarefas.',
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Titulo',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o titulo.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Descricao',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
                minLines: 2,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a descricao.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                key: ValueKey('dono-$donoValue-${usuarios.length}'),
                initialValue: donoValue,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Dono',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                items: usuarios
                    .where((usuario) => usuario.id != null)
                    .map(
                      (usuario) => DropdownMenuItem<int>(
                        value: usuario.id,
                        child: Text(usuario.nome),
                      ),
                    )
                    .toList(),
                onChanged: carregandoUsuarios || usuarios.isEmpty
                    ? null
                    : (value) => setState(() => _donoSelecionadoId = value),
                validator: (value) {
                  if (value == null) {
                    return 'Selecione o dono.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: ValueKey('status-inicial-$_statusInicial'),
                initialValue: _statusInicial,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Status inicial',
                  prefixIcon: Icon(Icons.flag_outlined),
                ),
                items: Tarefa.statusOptions
                    .map(
                      (status) => DropdownMenuItem<String>(
                        value: status,
                        child: Text(_statusLabel(status)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _statusInicial = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _salvandoTarefa || usuarios.isEmpty
                    ? null
                    : _criarTarefa,
                icon: _salvandoTarefa
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_task),
                label: const Text('Salvar tarefa'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTarefaCard(Tarefa tarefa, List<Usuario> usuarios) {
    final tarefaId = tarefa.id;
    final amigosIds = tarefa.amigos
        .map((amigo) => amigo.id)
        .whereType<int>()
        .toSet();
    final amigosDisponiveis = usuarios
        .where(
          (usuario) =>
              usuario.id != null &&
              usuario.id != tarefa.dono?.id &&
              !amigosIds.contains(usuario.id),
        )
        .toList();

    final selecionado = tarefaId == null
        ? null
        : _amigoSelecionadoPorTarefa[tarefaId];
    final amigoValue =
        amigosDisponiveis.any((usuario) => usuario.id == selecionado)
        ? selecionado
        : null;
    final atualizandoStatus =
        tarefaId != null && _statusEmAtualizacao.contains(tarefaId);
    final compartilhando =
        tarefaId != null && _tarefasCompartilhando.contains(tarefaId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(Icons.task_alt),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tarefa.titulo,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (tarefa.descricao.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(tarefa.descricao),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 178,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('status-${tarefa.id}-${tarefa.status}'),
                    initialValue: Tarefa.statusOptions.contains(tarefa.status)
                        ? tarefa.status
                        : 'PENDENTE',
                    decoration: const InputDecoration(
                      isDense: true,
                      border: OutlineInputBorder(),
                      labelText: 'Status',
                    ),
                    items: Tarefa.statusOptions
                        .map(
                          (status) => DropdownMenuItem<String>(
                            value: status,
                            child: Text(_statusLabel(status)),
                          ),
                        )
                        .toList(),
                    onChanged: atualizandoStatus
                        ? null
                        : (status) {
                            if (status != null) {
                              _atualizarStatus(tarefa, status);
                            }
                          },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: Text('Dono: ${tarefa.dono?.nome ?? 'Nao informado'}'),
                ),
                Chip(
                  avatar: const Icon(Icons.group_outlined, size: 18),
                  label: Text('Amigos: ${tarefa.amigos.length}'),
                ),
              ],
            ),
            if (tarefa.amigos.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                tarefa.amigos.map((amigo) => amigo.nome).join(', '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const Divider(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final dropdown = DropdownButtonFormField<int>(
                  key: ValueKey('amigo-$tarefaId-$amigoValue'),
                  initialValue: amigoValue,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Compartilhar com',
                    prefixIcon: Icon(Icons.person_add_alt),
                  ),
                  items: amigosDisponiveis
                      .map(
                        (usuario) => DropdownMenuItem<int>(
                          value: usuario.id,
                          child: Text(usuario.nome),
                        ),
                      )
                      .toList(),
                  onChanged: amigosDisponiveis.isEmpty || tarefaId == null
                      ? null
                      : (value) => setState(
                          () => _amigoSelecionadoPorTarefa[tarefaId] = value,
                        ),
                );

                final botao = FilledButton.icon(
                  onPressed: compartilhando || amigosDisponiveis.isEmpty
                      ? null
                      : () => _compartilhar(tarefa),
                  icon: compartilhando
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.ios_share),
                  label: const Text('Compartilhar'),
                );

                if (constraints.maxWidth < 520) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [dropdown, const SizedBox(height: 12), botao],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: dropdown),
                    const SizedBox(width: 12),
                    botao,
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  static String _statusLabel(String status) {
    switch (status) {
      case 'EM_ANDAMENTO':
        return 'Em andamento';
      case 'CONCLUIDA':
        return 'Concluida';
      default:
        return 'Pendente';
    }
  }
}

class _InlineNotice extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InlineNotice({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon),
            const SizedBox(width: 8),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _EstadoVazio extends StatelessWidget {
  final IconData icon;
  final String text;

  const _EstadoVazio({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          Text(text, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
