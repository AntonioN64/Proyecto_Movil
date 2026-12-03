import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../utils.dart';

class TareaTile extends StatelessWidget {
  final Tarea tarea;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final ValueChanged<bool?>? onCheck;
  final bool seleccionada;

  const TareaTile({
    super.key,
    required this.tarea,
    this.onTap,
    this.onLongPress,
    this.onCheck,
    this.seleccionada = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = colorPrioridad(tarea.prioridad);
    final vencida = !tarea.completada && tarea.fecha.isBefore(DateTime.now());

    return Card(
      clipBehavior: Clip.antiAlias,
      color: seleccionada ? Theme.of(context).colorScheme.secondaryContainer : null,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Checkbox(value: tarea.completada, onChanged: onCheck),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tarea.titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: tarea.completada ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${tarea.materiaNombre ?? ''} · ${formatoFechaCorta(tarea.fecha)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: vencida ? Colors.red : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      textoPrioridad(tarea.prioridad),
                      style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
