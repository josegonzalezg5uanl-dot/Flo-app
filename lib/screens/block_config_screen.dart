import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/block_config_provider.dart';
import '../theme/app_theme.dart';

class BlockConfigScreen extends StatefulWidget {
  const BlockConfigScreen({super.key});

  @override
  State<BlockConfigScreen> createState() => _BlockConfigScreenState();
}

class _BlockConfigScreenState extends State<BlockConfigScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Consumer<BlockConfigProvider>(
          builder: (context, provider, child) {
            return CustomScrollView(
              slivers: [
                // AppBar
                SliverAppBar(
                  expandedHeight: 100,
                  pinned: true,
                  leading: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    title: const Text(
                      'Configurar Bloques',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    background: Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                      ),
                    ),
                  ),
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.restore),
                      onPressed: () => _showResetDialog(context, provider),
                      tooltip: 'Restaurar valores por defecto',
                    ),
                  ],
                ),

                // Instrucciones
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Card(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.cardGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: AppTheme.primaryBlue),
                                SizedBox(width: 8),
                                Text(
                                  'Instrucciones',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              '• Configura los bloques de tiempo para tu día\n'
                              '• Los bloques no pueden solaparse\n'
                              '• Debe haber al menos un bloque\n'
                              '• Tap en un bloque para editarlo',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white70,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Lista de bloques
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final block = provider.blocks[index];
                        return _buildBlockCard(context, provider, block, index);
                      },
                      childCount: provider.blocks.length,
                    ),
                  ),
                ),

                // Botón agregar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton.icon(
                      onPressed: () => _showAddBlockDialog(context, provider),
                      icon: const Icon(Icons.add),
                      label: const Text('Agregar Bloque'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryPurple,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBlockCard(
    BuildContext context,
    BlockConfigProvider provider,
    Map<String, String> block,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          onTap: () => _showEditBlockDialog(context, provider, block, index),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: BoxDecoration(
              gradient: AppTheme.cardGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        block['name'] ?? 'Bloque',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${block['start']} - ${block['end']}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (provider.blocks.length > 1)
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    onPressed: () => _showDeleteDialog(context, provider, index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditBlockDialog(
    BuildContext context,
    BlockConfigProvider provider,
    Map<String, String> block,
    int index,
  ) {
    showDialog(
      context: context,
      builder: (context) => _BlockEditDialog(
        provider: provider,
        block: block,
        index: index,
      ),
    );
  }

  void _showAddBlockDialog(BuildContext context, BlockConfigProvider provider) {
    showDialog(
      context: context,
      builder: (context) => _BlockEditDialog(
        provider: provider,
        isNew: true,
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    BlockConfigProvider provider,
    int index,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Eliminar Bloque', style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Estás seguro de que quieres eliminar este bloque?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await provider.deleteBlock(index);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bloque eliminado')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, BlockConfigProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('Restaurar Valores por Defecto', style: TextStyle(color: Colors.white)),
        content: const Text(
          '¿Quieres restaurar los bloques a los valores por defecto?\n\n'
          '• Mañana: 07:00 - 11:00\n'
          '• Tarde: 11:00 - 15:00\n'
          '• Noche: 15:00 - 19:00',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await provider.resetToDefault();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Bloques restaurados')),
                );
              }
            },
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
  }
}

class _BlockEditDialog extends StatefulWidget {
  final BlockConfigProvider provider;
  final Map<String, String>? block;
  final int? index;
  final bool isNew;

  const _BlockEditDialog({
    required this.provider,
    this.block,
    this.index,
    this.isNew = false,
  });

  @override
  State<_BlockEditDialog> createState() => _BlockEditDialogState();
}

class _BlockEditDialogState extends State<_BlockEditDialog> {
  late TextEditingController _nameController;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.block?['name'] ?? 'Nuevo Bloque',
    );
    
    if (widget.block != null) {
      _startTime = _parseTime(widget.block!['start']!);
      _endTime = _parseTime(widget.block!['end']!);
    } else {
      _startTime = const TimeOfDay(hour: 8, minute: 0);
      _endTime = const TimeOfDay(hour: 12, minute: 0);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTime(TimeOfDay time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surfaceColor,
      title: Text(
        widget.isNew ? 'Nuevo Bloque' : 'Editar Bloque',
        style: const TextStyle(color: Colors.white),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Nombre del Bloque',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primaryPurple),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.schedule, color: Colors.white70),
              title: const Text('Hora de Inicio', style: TextStyle(color: Colors.white70)),
              subtitle: Text(
                _formatTime(_startTime),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _startTime,
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark(),
                      child: child!,
                    );
                  },
                );
                if (time != null) {
                  setState(() {
                    _startTime = time;
                  });
                }
              },
            ),
            const Divider(color: Colors.white24),
            ListTile(
              leading: const Icon(Icons.schedule, color: Colors.white70),
              title: const Text('Hora de Fin', style: TextStyle(color: Colors.white70)),
              subtitle: Text(
                _formatTime(_endTime),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _endTime,
                  builder: (context, child) {
                    return Theme(
                      data: ThemeData.dark(),
                      child: child!,
                    );
                  },
                );
                if (time != null) {
                  setState(() {
                    _endTime = time;
                  });
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () async {
            final block = {
              'name': _nameController.text,
              'start': _formatTime(_startTime),
              'end': _formatTime(_endTime),
            };

            try {
              if (widget.isNew) {
                await widget.provider.addBlock(block);
              } else if (widget.index != null) {
                await widget.provider.updateBlock(widget.index!, block);
              }
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      widget.isNew ? 'Bloque agregado' : 'Bloque actualizado',
                    ),
                  ),
                );
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(e.toString()),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
