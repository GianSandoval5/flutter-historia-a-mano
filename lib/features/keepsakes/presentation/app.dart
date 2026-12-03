import 'package:material_ui/material_ui.dart';

import '../domain/keepsake.dart';
import 'keepsake_store.dart';

const _ink = Color(0xFF342821);
const _clay = Color(0xFFB76549);
const _parchment = Color(0xFFF8F1E7);
const _sage = Color(0xFF677D6D);

class HistoriaAManoApp extends StatelessWidget {
  const HistoriaAManoApp({required this.store, super.key});

  final KeepsakeStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Historia a Mano',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _clay,
          brightness: Brightness.light,
          surface: _parchment,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBF5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFBF5),
          foregroundColor: _ink,
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          color: Color(0xFFF5EBDD),
          margin: EdgeInsets.zero,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: CollectionScreen(store: store),
    );
  }
}

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({required this.store, super.key});

  final KeepsakeStore store;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.addListener(_changed);
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.store.refresh());
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openForm() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => KeepsakeFormScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historia a Mano'),
            Text(
              'Objetos con memoria',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Ver resumen',
            onPressed: store.items.isEmpty
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => InsightsScreen(store: store),
                    ),
                  ),
            icon: const Icon(Icons.auto_graph_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Registrar objeto'),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: RefreshIndicator(
              onRefresh: store.refresh,
              child: _CollectionBody(store: store),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionBody extends StatelessWidget {
  const _CollectionBody({required this.store});

  final KeepsakeStore store;

  @override
  Widget build(BuildContext context) {
    if (store.busy && store.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (store.error != null && store.items.isEmpty) {
      return _StatusView(
        icon: Icons.cloud_off_rounded,
        title: 'No pudimos abrir tu colección',
        detail: store.error!,
        actionLabel: 'Reintentar',
        onAction: store.refresh,
      );
    }
    if (store.items.isEmpty) {
      return const _StatusView(
        icon: Icons.inventory_2_outlined,
        title: 'Tu colección empieza aquí',
        detail: 'Registra un objeto importante y conserva su origen, sus recuerdos y cuidados.',
      );
    }
    final items = store.sorted();
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _SummaryCard(store: store);
        }
        final item = items[index - 1];
        return Semantics(
          button: true,
          label: 'Abrir ${item.title}, ${categoryText(item.category)}',
          child: Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: _sage,
                foregroundColor: Colors.white,
                child: Icon(_categoryIcon(item.category)),
              ),
              title: Text(
                item.title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  '${categoryText(item.category)} · ${item.stories.length} recuerdos · '
                  '${item.careTasks.where((task) => !task.done).length} cuidados pendientes',
                ),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      KeepsakeDetailScreen(store: store, keepsakeId: item.id),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});
  final KeepsakeStore store;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _ink,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 28,
          runSpacing: 14,
          children: [
            _Metric(value: '${store.items.length}', label: 'objetos'),
            _Metric(value: '${store.storyCount()}', label: 'recuerdos'),
            _Metric(
              value: '${store.completedCareCount()}',
              label: 'cuidados hechos',
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$value $label',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label, style: const TextStyle(color: Color(0xFFE4D6C5))),
        ],
      ),
    );
  }
}

class KeepsakeFormScreen extends StatefulWidget {
  const KeepsakeFormScreen({required this.store, super.key});
  final KeepsakeStore store;

  @override
  State<KeepsakeFormScreen> createState() => _KeepsakeFormScreenState();
}

class _KeepsakeFormScreenState extends State<KeepsakeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _origin = TextEditingController();
  final _significance = TextEditingController();
  KeepsakeCategory _category = KeepsakeCategory.object;

  @override
  void dispose() {
    _title.dispose();
    _origin.dispose();
    _significance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final now = DateTime.now();
    final value = Keepsake(
      id: 'obj-${now.microsecondsSinceEpoch}',
      title: _title.text.trim(),
      category: _category,
      origin: _origin.text.trim(),
      significance: _significance.text.trim(),
      registeredAt: now,
    );
    final ok = await widget.store.save(value);
    if (!mounted) {
      return;
    }
    if (ok) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.store.error ?? 'No se pudo guardar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo objeto')),
      body: _FormShell(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Documenta la historia, no el precio',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'Los datos de demostración son privados al entorno local de MobileLab.',
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('title-field'),
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Nombre del objeto',
                ),
                textInputAction: TextInputAction.next,
                maxLength: 80,
                validator: (value) => _required(value, 'Escribe un nombre.'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<KeepsakeCategory>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: KeepsakeCategory.values
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(categoryText(value)),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _origin,
                decoration: const InputDecoration(
                  labelText: 'Origen o procedencia',
                  hintText: 'Ej. regalo de mi abuela en 2008',
                ),
                maxLength: 160,
                validator: (value) =>
                    _required(value, 'Cuenta de dónde viene.'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _significance,
                decoration: const InputDecoration(
                  labelText: 'Por qué es importante',
                ),
                minLines: 3,
                maxLines: 5,
                maxLength: 400,
                validator: (value) =>
                    _required(value, 'Explica qué representa.'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('save-object'),
                onPressed: widget.store.busy ? null : _save,
                icon: const Icon(Icons.bookmark_add_outlined),
                label: Text(
                  widget.store.busy ? 'Guardando…' : 'Guardar objeto',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KeepsakeDetailScreen extends StatefulWidget {
  const KeepsakeDetailScreen({
    required this.store,
    required this.keepsakeId,
    super.key,
  });

  final KeepsakeStore store;
  final String keepsakeId;

  @override
  State<KeepsakeDetailScreen> createState() => _KeepsakeDetailScreenState();
}

class _KeepsakeDetailScreenState extends State<KeepsakeDetailScreen> {
  @override
  void initState() {
    super.initState();
    widget.store.addListener(_changed);
  }

  @override
  void dispose() {
    widget.store.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _delete(Keepsake value) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este objeto?'),
        content: const Text('También se eliminarán sus recuerdos y cuidados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (accepted != true) {
      return;
    }
    final ok = await widget.store.remove(value.id);
    if (mounted && ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.store.byId(widget.keepsakeId);
    if (value == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const _StatusView(
          icon: Icons.search_off_rounded,
          title: 'Este objeto ya no está disponible',
          detail: 'Regresa a la colección para continuar.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(value.title),
        actions: [
          IconButton(
            tooltip: 'Eliminar objeto',
            onPressed: () => _delete(value),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: _FormShell(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            _HeroDetail(value: value),
            const SizedBox(height: 24),
            _SectionHeader(
              title: 'Recuerdos',
              action: 'Añadir',
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => StoryFormScreen(
                    store: widget.store,
                    keepsakeId: value.id,
                  ),
                ),
              ),
            ),
            if (value.stories.isEmpty)
              const _InlineEmpty(text: 'Aún no has añadido recuerdos.')
            else
              ...value.stories.map(
                (story) => ListTile(
                  leading: const Icon(Icons.auto_stories_outlined),
                  title: Text(story.title),
                  subtitle: Text(story.detail),
                ),
              ),
            const SizedBox(height: 20),
            _SectionHeader(
              title: 'Cuidados preventivos',
              action: 'Programar',
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) =>
                      CareFormScreen(store: widget.store, keepsakeId: value.id),
                ),
              ),
            ),
            if (value.careTasks.isEmpty)
              const _InlineEmpty(text: 'No hay cuidados programados.')
            else
              ...value.careTasks.map(
                (task) => CheckboxListTile(
                  value: task.done,
                  title: Text(task.title),
                  subtitle: Text(
                    task.done
                        ? 'Completado${task.completionNote.isEmpty ? '' : ': ${task.completionNote}'}'
                        : 'Pendiente · ${_date(task.plannedFor)}',
                  ),
                  onChanged: task.done
                      ? null
                      : (_) async {
                          final updated = value.completeCareTask(
                            task.id,
                            'Completado desde la ficha',
                          );
                          await widget.store.save(updated);
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class StoryFormScreen extends StatefulWidget {
  const StoryFormScreen({
    required this.store,
    required this.keepsakeId,
    super.key,
  });
  final KeepsakeStore store;
  final String keepsakeId;

  @override
  State<StoryFormScreen> createState() => _StoryFormScreenState();
}

class _StoryFormScreenState extends State<StoryFormScreen> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _detail = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) {
      return;
    }
    final current = widget.store.byId(widget.keepsakeId);
    if (current == null) {
      return;
    }
    final now = DateTime.now();
    final updated = current.addStory(
      KeepsakeStory(
        id: 'rec-${now.microsecondsSinceEpoch}',
        title: _title.text.trim(),
        detail: _detail.text.trim(),
        occurredAt: now,
      ),
    );
    final ok = await widget.store.save(updated);
    if (mounted && ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo recuerdo')),
      body: _FormShell(
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Título'),
                maxLength: 80,
                validator: (value) => _required(value, 'Escribe un título.'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _detail,
                decoration: const InputDecoration(
                  labelText: 'Qué pasó y por qué lo recuerdas',
                ),
                minLines: 4,
                maxLines: 7,
                maxLength: 400,
                validator: (value) => _required(value, 'Cuenta el recuerdo.'),
              ),
              FilledButton(
                onPressed: _save,
                child: const Text('Guardar recuerdo'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CareFormScreen extends StatefulWidget {
  const CareFormScreen({
    required this.store,
    required this.keepsakeId,
    super.key,
  });
  final KeepsakeStore store;
  final String keepsakeId;

  @override
  State<CareFormScreen> createState() => _CareFormScreenState();
}

class _CareFormScreenState extends State<CareFormScreen> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  late DateTime _plannedFor;

  @override
  void initState() {
    super.initState();
    _plannedFor = DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) {
      return;
    }
    final current = widget.store.byId(widget.keepsakeId);
    if (current == null) {
      return;
    }
    final now = DateTime.now();
    final updated = current.addCareTask(
      CareTask(
        id: 'cuidado-${now.microsecondsSinceEpoch}',
        title: _title.text.trim(),
        plannedFor: _plannedFor,
      ),
    );
    final ok = await widget.store.save(updated);
    if (mounted && ok) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Programar cuidado')),
      body: _FormShell(
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Registra una acción prudente',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                'La app organiza recordatorios; no reemplaza la evaluación de un conservador profesional.',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Acción',
                  hintText: 'Ej. revisar el estado del sobre',
                ),
                maxLength: 100,
                validator: (value) => _required(value, 'Describe el cuidado.'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Fecha prevista'),
                subtitle: Text(_date(_plannedFor)),
                trailing: const Icon(Icons.calendar_month_outlined),
                onTap: () async {
                  final result = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    initialDate: _plannedFor,
                  );
                  if (result != null) {
                    setState(() => _plannedFor = result);
                  }
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _save,
                child: const Text('Guardar cuidado'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({required this.store, super.key});
  final KeepsakeStore store;

  @override
  Widget build(BuildContext context) {
    final stories =
        store.items
            .expand(
              (item) => item.stories.map((story) => (item: item, story: story)),
            )
            .toList()
          ..sort((a, b) => b.story.occurredAt.compareTo(a.story.occurredAt));
    final pending = store.items
        .expand((item) => item.careTasks)
        .where((task) => !task.done)
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Resumen de la colección')),
      body: _FormShell(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _InsightCard(label: 'Objetos', value: '${store.items.length}'),
                _InsightCard(label: 'Recuerdos', value: '${stories.length}'),
                _InsightCard(label: 'Pendientes', value: '$pending'),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Línea de recuerdos',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (stories.isEmpty)
              const _InlineEmpty(text: 'Aún no hay recuerdos para mostrar.')
            else
              ...stories.map(
                (entry) => ListTile(
                  leading: const Icon(Icons.history_edu_rounded),
                  title: Text(entry.story.title),
                  subtitle: Text(
                    '${entry.item.title} · ${_date(entry.story.occurredAt)}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        width: 150,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroDetail extends StatelessWidget {
  const _HeroDetail({required this.value});
  final Keepsake value;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: _ink,
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_categoryIcon(value.category), color: Colors.white, size: 34),
            const SizedBox(height: 14),
            Text(
              categoryText(value.category).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFD9B79E),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value.origin,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 12),
            Text(
              value.significance,
              style: const TextStyle(color: Color(0xFFEFE3D4)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onPressed,
  });
  final String title;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ),
        TextButton.icon(
          onPressed: onPressed,
          icon: const Icon(Icons.add_rounded),
          label: Text(action),
        ),
      ],
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(Icons.inbox_outlined),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    );
  }
}

class _StatusView extends StatelessWidget {
  const _StatusView({
    required this.icon,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
  });
  final IconData icon;
  final String title;
  final String detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 100),
        Icon(icon, size: 64, color: _clay),
        const SizedBox(height: 20),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(detail, textAlign: TextAlign.center),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 24),
          Center(
            child: FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ),
        ],
      ],
    );
  }
}

class _FormShell extends StatelessWidget {
  const _FormShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: child,
      ),
    );
  }
}

String? _required(String? value, String message) {
  if (value == null || value.trim().isEmpty) {
    return message;
  }
  return null;
}

String _date(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = value.month.toString().padLeft(2, '0');
  return '$day/$month/${value.year}';
}

IconData _categoryIcon(KeepsakeCategory value) => switch (value) {
  KeepsakeCategory.photo => Icons.photo_outlined,
  KeepsakeCategory.letter => Icons.mail_outline_rounded,
  KeepsakeCategory.book => Icons.menu_book_outlined,
  KeepsakeCategory.textile => Icons.checkroom_outlined,
  KeepsakeCategory.object => Icons.watch_outlined,
  KeepsakeCategory.other => Icons.category_outlined,
};
